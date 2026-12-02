---
name: fan-out
description: Turn a pile of work that one session cannot hold (GitHub issues, a TODOS file, ClickUp cards, a list of review comments, the user's asks) into a plan table, split it into disjoint units, and run those units through a fixed flow of sub-agents — one read-only advisor, this session as the only reviewer, and 2-5 workers per wave, with each role's model chosen per run and written into the plan table, the advisor reached as an `hc` tab or a read-only sub-agent, the plan gated on the user's approval, and a closing round where the advisor returns SHIP or NOT SHIP before a merge that also needs the user's go. Every unit leaves evidence — the command, its result line, the diff. Use when the user says "run this in parallel", "fan it out", "split this across agents", "get the whole backlog done", "there are 20 issues, go", "work the wave", "use workers for this", "ask the advisor tab", "clear the pile", or hands over a list of issues, cards or review comments that will not fit in one session.
---

# fan-out: the pile, the plan, the waves, the proof

One session holds one thread. A pile of 20 items does not fit, so the plan is cut into units that cannot collide.

```
advisor ──feedback──▶ reviewer ──briefs──▶ worker 1
                        ▲  │              ▶ worker 2
                        │  └─────────────▶ worker 3
                        └──── results ───────┘        proofs ──▶ the report
```

| Role | Who | May | May never |
|---|---|---|---|
| advisor | one read-only sub-agent | report findings and the cheapest order | rewrite the plan, touch a file |
| reviewer | this session, one only | split, write briefs, re-run checks, give verdicts | build a unit itself |
| worker | 2-5 sub-agents per wave | edit its own unit, run its check | verify itself, commit, push, leave its unit |

A worker's summary describes intent, not outcome. The reviewer re-runs every check; a row without a command is undone.

## Step 0. Models: chosen per run, never fixed here

This skill names no model for any role. The model running the skill decides, and the user can override that decision
at any time. What the skill enforces is the relation between the roles, not a roster.

| Rule | Why |
|---|---|
| The advisor is at least as strong as the reviewer | Its job is judgement over the whole plan, once. The reviewer can only check what it understood |
| A worker is cheaper per token than the reviewer | The reviewer re-runs and re-reads what the worker produced. If the worker is stronger, the weaker side writes the check |
| A worker that fails its check twice goes up a tier, not round again | A third attempt on the same model is the same answer with more tokens |
| Every spawn carries an explicit `model:` | Inheriting is a decision too, and an unrecorded one. Inherit when the role is the session, and say so |
| The model is written into the plan table, per unit | Cost per unit is then auditable afterwards, not remembered |

Price a role by its shape, not by a leaderboard: the advisor is one call with a large input and a small output; the
reviewer is many turns with a large cache; the workers are many small jobs whose output is worth nothing unless the
check passes.

A fixed roster in this file would be stale within a week, and it would override the session the user deliberately
started. `models.md` beside this file holds prices and indexes with the date they were read: reference for the moment
someone asks "which model", never a default for a role. A free tier, where one exists, is the cheapest rung — whether
the reviewer uses it for the workers is the reviewer's call, not this file's.

## Step 1. Scope the pile

Read the input as it is: `gh issue list --state open`, the TODOS file, the cards, the review comments, the user's
list. Do not plan from titles. Build one list: the item, its source (issue number, card id, `TODOS.md:41`, the PR
comment link), and the file or folder it touches.

Done when every item has its source and its file, and items with no answerable scope are listed as open questions.

## Step 2. The advisor pass, over herdr

Three modes, and the flow is the same in all of them: the reviewer sends, waits, reads, and decides.

| Mode | How the advisor is reached |
|---|---|
| **An advisor tab (the default)**, Claude Sonnet in Claude Code or a pi session in another tab | `hc send` the brief, `hc wait`, `hc read`. The protocol, the markers and the failure cases are in `herdr-protocol.md` beside this file |
| Same session | A read-only sub-agent on the session's model, briefed with the four questions below |
| Out of band, no herdr | The user pastes the brief and returns the answer. It arrives as text, so it is a claim until the reviewer cites it |

Find the tab first, and address it by what it is rather than by its address:

```sh
hc ls --json          # match status.app + labels.where, never a hardcoded t5
```

The brief, whichever mode: the plan table, the paths the units touch, and four questions. Max 10 findings, each with
one line of reason and one line of evidence.

```
Read-only: do not edit a file, do not write a plan.
(1) which unit will fail and why, (2) which item is missing from the pile,
(3) which premise is wrong and what the code says instead, (4) the cheapest order.
```

The advisor is told to answer **to the reviewer**, not to the user: it is a second opinion on this plan, and the
reviewer is the one who turns it into work. Read the answer back, then take or reject each finding, one line each
(`api/x.ts:88` moved).

The advisor has two touchpoints at most: once on the plan, before wave 1, and once on the pull request, after the
last wave. A third round means the plan was wrong, and the plan goes back to the user.

> **Gate 1.** Show the user the brief before it is sent, and send nothing until they say go. `hc send` types into a
> tab a person is paying for.

## Step 3. The plan table (the only plan of record, the briefs quote it)

| Unit | Aim (one line) | Files it may touch | The check that proves it | Model | Wave | Owner role |
|---|---|---|---|---|---|---|
| u2 | Reject an empty CSV header | `src/import/csv.ts`, `csv.test.ts` | `bun test csv` | `opencode-go/hy4-flash` | 1 | implementor |

| Rule | Why |
|---|---|
| A unit is one file plus its test, at most 3 files | A bigger unit cannot fit one brief or one diff read |
| A unit that needs a flow trace is split by flow first | Tracking state across files is where a worker fabricates |
| Two units in one wave never share a file | Two writers on one file in one wave lose edits |
| The check must fail when the unit is broken | A check that passes on the buggy code proves nothing |

Done when all six cells are filled, no two rows in a wave share a file, and each check was seen failing on this code.

> **Gate 2.** No worker is spawned until the user approves this table. It is the last moment where changing the plan
> costs nothing, and the first moment where every unit's model and file set is visible in one place.

## Step 4. Waves

Order by dependency, then by what unblocks the most other units. 3-5 units per wave: fewer wastes the wave, more and
the reviewer stops reading diffs.

Stop rule: 40 tool calls with no edit means stop and report — a worker that cannot start, a check that cannot run, a
file that keeps moving. No wave starts while a unit of the last one is unfixed.

## Step 5. The worker brief: five parts, nothing else

```
1. Unit: u2 — reject an empty CSV header. Why: issue #431, a header-only file imports as zero rows silently.
2. Files: src/import/csv.ts:120-160 (the header read), and src/import/csv.test.ts (add the failing case first).
3. Check: `bun test csv`, paste its result line and the line from before your edit.
4. Do not touch: any other file, git (no commit, no push), or another unit's test. A file outside the unit means
   stop and return that finding.
5. Return the diff and the command output, nothing else. No summary of intent.
```

The model is not part of the brief. It goes in the spawn call (`model: "opencode-go/hy4-flash"`), because a brief
is prose and a model is a decision. Free ids (`hy4-flash-free`, `mimo-v2.6-flash-free`, `deepseek-v4.1-flash-free`)
belong to provider `opencode`; `opencode-go`'s only free ids are `beam-free` and `iceman-contributor-free`.

The reviewer re-splits a unit that outgrew itself; it never widens one mid-wave.

## Step 6. The return position: re-run, read, one verdict

| Verdict | When | What happens |
|---|---|---|
| Accept | The check passes and the diff stays in its files | The unit is done; its row enters the proof table |
| Fix | The check fails, or the unit returns a summary and no output | Back to the same worker with the failing output pasted in. At most twice |
| Hand back | The second fix fails, or the unit needs a file outside itself | A blocked item with one question for the user. It leaves the wave |
| Revert | The diff touches files outside the unit, or the check passes without a working edit | Discard, re-brief the unit, never re-brief blind |

## Step 7. Proofs and the closing report

| Unit | Model | The command | Its result line | Diff |
|---|---|---|---|---|
| u2 | `opencode-go/hy4-flash` | `bun test csv` | `1 pass, 0 fail` | `src/import/csv.ts:120` |

The report is four blocks: what landed (the proof table), what is blocked (each with its one question), what was
rejected from the advisor and why, and what was not run. Name the commands so an auditor can re-run them; a row
without a command is not done.

## Step 8. The PR round: the advisor reviews it, the reviewer fixes it, SHIP merges it

The wave ends with a proof table, not with a pull request. The PR is its own round because it is where the advisor
sees the work as a whole.

1. **Open the PR** — only after the user's go. Body: the proof table, the units, and the one unit that was blocked.
2. **Ask the advisor to review it, over herdr**: the PR url, the proof table, and three questions — does the diff
   stay in the planned files, does each check fail when its code is broken, what breaks for a user after merge. The
   first line of the answer must be `SHIP` or `NOT SHIP`. The template is in `herdr-protocol.md`.
3. **`NOT SHIP`** — each finding becomes a unit, re-briefed to the worker that owned that file, with the finding
   pasted in. One new commit per finding, then the same PR, then one more review. Two rounds; a third is the user's
   call, because the plan was wrong, not the workers.
4. **`SHIP`** — the reviewer re-runs the proof table one last time itself, nothing else. Then gate 3.

> **Gate 3** covers the push and the PR. **Gate 4** covers the merge: show the advisor's verdict and the proof table,
> and merge only on the user's go. If the advisor is asked to merge, the message says which commit to merge and
> nothing else.

A `SHIP` that the reviewer's own re-run contradicts is not a ship: report the contradiction and stop. The reviewer's
command beats the advisor's opinion, always.

## Step 9. When not to fan out, said plainly before dispatching

| Situation | Do this instead |
|---|---|
| Fewer than about 5 units | One agent, one plan, in order |
| All units on one file | One agent. Two writers on one file are a merge, not a wave |
| A job one good session finishes | One session. A fleet costs 3-7x in time and tokens |
| No check can be named | Not a unit yet. Scope it smaller until a command proves it |

Fan-out pays when units are independent and each check fails when broken. Without both, it is a fleet in circles.
