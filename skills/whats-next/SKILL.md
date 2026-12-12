---
name: whats-next
description: Answer "where does everything stand, and what do I do next?" in one read. It gathers the live project state (working tree, PRs, issues, cards, state file, TODOS Next, docs questions, recent failures, user asks), merges items that describe the same thing, gives every open item a weight with the arithmetic visible, sorts them into P0-P3, drops what is already done, and asks the user how wide the next plan should be before anything starts. The list is not a set of plans — the user says which items the plan covers and one plan covers exactly those. Use when the user says "what's next", "where do we stand", "where does everything stand", "what is the state of things", "what should I do next", "status of everything", "give me the picture", "what is left", "what is on fire", "triage the backlog", "what do I do this week", "I am back after a week, what happened", or asks what to work on now without naming a single task — even when they do not name this skill.
---

# whats-next: the state, the weight, the next thing

One read answers two questions: where everything stands, and what to do next. This skill reads only. It starts no
work, writes no file, commits nothing.

## Step 1. Gather the live state

Fetch once, read once. A list built from memory of an earlier turn is not state. Each row carries its source and the
time it was read.

| Source | Run or read | If missing |
|---|---|---|
| Working tree and branches | `git status --short`, `git log --oneline -15`, `git branch -vv` | Not a repo: say so, skip the git rows |
| Open pull requests and their checks | `gh pr list` when `gh` exists (see below), else `git log --all`, the PR branch, or the user | One line: "PR state unavailable, no `gh`" |
| Open issues | The repo's issue list when it has one, else only what the user pastes | One line: "issue state unavailable" |
| Session state | `~/.agent/STATE.md`: branch, last 3 decisions, top open task | Absent: say so and continue |
| Project backlog | The project's `TODOS.md` "Next" | Absent: the docs questions row covers it |
| Open questions | The project's `docs/` open questions file | Absent: say which file was looked for |
| Recent failures | CI logs, the app's error log, the last deploy's result | No access: name it as unknown, not as green |
| The user's asks | This conversation, from the start of the session | None yet: say so |

**Check for `gh` first.** Run `command -v gh`. When it prints nothing, pull-request and issue state have to come from
`git`, from the ClickUp tool, or from the user, and the report names them as unavailable in that run — every time.

Done when every row in the table is either read with a timestamp or recorded as unavailable with its reason.

## Step 2. Merge by subject, not by source

One card, one issue and one TODO line that describe the same thing are one item. The merged item lists which sources
named it. An item with three sources is usually more urgent than one with one source, because three places drifted
apart and none of them closed it. Say that in its row.

## Step 3. Weight each item, with the arithmetic shown

Five inputs, each scored 1-5, each with a one-line reason:

| Input | 5 | 1 |
|---|---|---|
| Impact | A customer or money breaks | An internal annoyance |
| Reach | Many flows or people | One screen, one person |
| Age | Waited a long time, from the dates in its sources | Opened today |
| Leak | Grows if left alone (data drift, backlog, a security gap) | Stays exactly as it is |
| Confidence | The evidence is a command or a file and line | A claim with nothing behind it |

The weight: `Impact x Reach + Age + Leak`. Keep the formula literal in the table, so a human argues with one row
instead of the whole list. A Confidence of 1-2 drops the item one band, and the reason says what would raise it.

| Item | Sources | Impact | Reach | Age | Leak | Conf | Weight | Band |
|---|---|---|---|---|---|---|---|---|
| Go-live blocks on a wrong tax line | card, docs | 5 (money) | 4 | 3 | 4 | 4 | 27 | P0 |

## Step 4. Bands

| Band | Meaning |
|---|---|
| P0 | A person or money is blocked today |
| P1 | This week |
| P2 | Next |
| P3 | Stale, answered, or already done |

Every item lands in exactly one band, and the band follows from the weight, not from how loudly the source said it.

## Step 5. The already-done check

Before an item is listed, search `git log` for the commit, the closed issue, and the docs for the claim. A list that
contains work already finished loses trust in the whole list, in this library and in every later one, so a finished
item goes to P3 with the commit that closed it. This has happened before; that is why the check is a step.

## Step 6. The summary, in plain words

Four short paragraphs, no tables: the one thing on fire; the three that matter this week; what looks urgent and is not,
with the reason; and what is unknown because a source could not be read.

## Step 7. The order

The top 5 in dependency order, not weight order. Say so, and say what reordering costs. **Not "the plan"** — most
of what is on fire is not plan work, and calling the list a plan is how a list of five acts became five plan files.

Every row carries its **kind**, because the kind decides where the work goes and whether it can be a plan at all:

| Kind | What it means | Where it goes |
|---|---|---|
| `code` | a diff plus a command that fails now and passes after | a plan's unit — the only kind that may |
| `housekeeping` | litter, a stale state file, a doc that lies — in the repo, no behaviour | a unit in the **same**
  plan; its gate is a count that goes to zero |
| `deploy` | a promote, a tag, a release run, an env change, an install | `flow/deploy.md`, a `<plan>.deploy.md` |
| `decision` | the user's own call, or a seat's verdict | the user, or the advisor seat |
| `message` | a reply on a PR, an issue, a card | done in the session, no plan |
| `custody` | a signature, a key, a sealed copy — other hands | the user, with a named person |

| Kind | What | The check that proves it done | Owns it | Unblocks |
|---|---|---|---|---|
| `code` | Fix the tax line mapping | `bun test tax` fails before, passes after | implementor | the go-live card |
| `deploy` | Tag and release 0.4.0 | the tag exists **after** the merge; not provable now | the human | on-prem installs |

Rules for this table, and they are the point of it:

- **A `code` row's check is a command.** If the check is "a tag exists", "a release run is green", "staging answers
  200", "the file is on your PC", "two signatures are dated" — the row is not `code`, whatever it looks like.
- **A plan may only be built from `code` and `housekeeping` rows** — and both go in the *same* plan. Deploy acts are not units: they cannot be checked before the merge
  they follow, so an approval gate on them is a gate on a decision already taken.
- **Name the hands each non-code row needs.** "you (router)", "you + CTO", "after lnd#111" is honest and belongs
  here — it is why the row is not work an agent can carry.

Then what to drop, and why (already done, misweighted, or not this user's call).

## Step 8. The width, then the approval gate and the routing

Nothing starts before the user picks. Report first, then stop.

**Count the `code` rows first, out loud.** If the top five contains none, say that instead of proposing a width:
"nothing here is plan work — four of these are yours to do and one is a deploy". A width question asked over zero
code rows invites the answer "all of them", which is how five non-code acts became a plan file.

**Ask for the width before the item.** Name the scope you would take and why — "the top three (P0 and the two P1s
that share a file set)" or "item 1 alone" — and let the user widen or narrow it. Whatever they choose is **one plan
with a unit per item**, never one plan per item: five artifacts for work that has not started is five approval
gates, five logs and five `-v2` corrections later. The user saying "all ten" is a ten-unit plan, not a refusal.

An item that can only be closed by an action outside the repo — a tag that ships after the merge, a deploy, a
credential, another person's click — is listed under a deploy heading, not in the plan's work. It is not an
acceptance criterion any PR can prove.

| The user picks | Then |
|---|---|
| Something to plan | `sdlc-plan` (it sizes the work first; XS gets no plan artifact) |
| A plan to run to a PR, in waves when it is wide | `sdlc-implement` |
| A design question before implementing | `sdlc-design` |
| Shipped code to deploy | `sdlc-deploy` |
| Shipped work to close out | `sdlc-maintain` |
| A ClickUp card, to plan or to fix | `clickup-work` |
| An evening queue | `overnight-queue` |
| A design question that needs a verdict | `architecture-evaluation-atam` |
| One item, small and clear | This session does it, after the user says go |

Route by size (`sdlc-plan` owns the gate): XS and S never become waves and get no design or grill phase;
M is a plan run sequentially; L is the only size that fans out, and the only one where the reviewer seat is
the default check rather than the verifier's gate line.

## Rules

- This skill reads only. It starts no work and writes no file.
- ClickUp is never read here. The user brings cards when they want them in the picture.
- A weight is a judgement. The reason column is what makes it reviewable, not the number.
- An item that reappears in three consecutive runs with no action is either misweighted or should be dropped. Say
  which, out loud, in the third run.
- A source that could not be read is listed, never dropped. Silence is not green.
- This skill proposes the width of the work, not the number of plans. One plan per approval gate.
