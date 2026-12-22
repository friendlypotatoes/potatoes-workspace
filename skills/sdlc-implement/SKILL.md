---
name: sdlc-implement
description: Run an approved plan to a pull request, in waves when it is wide. The procedure is ~/.agent/flow/implement.md; this skill is the trigger and it requires a plan that passes ~/.agent/bin/plan-check. Use when the user says "fan it out", "run it in parallel", "split this across agents", "work the wave", "use workers for this", hands over an approved plan, or brings back a reviewer's findings to fix. It stops at the PR — it does not plan, design, deploy or close out.
---

# sdlc-implement

Reads: `docs/plans/<slug>.md` (approved) · `~/.agent/flow/implement.md` (incl. the Foreman pool:
coordinator-spawned foreman+reviewer pairs sized by disjoint approved plans, `scripts/pool.sh`) ·
`~/.agent/models.md` · `~/.pi/agent/AGENTS.md`
Writes: a branch and a PR. Never the plan.
Then: hand the PR to the reviewer tab yourself (`templates/reviewer-brief.md` -> `/tmp/review-<n>.md`, then
`hc ls --json`, `hc put`, `hc send "REVIEW-<n>: read the brief and post your verdict on PR #<n>"`) and stop.
The PR opens ready for review, never as a draft, with the AC ledger in its body. A UI unit proves itself at the cheapest tier that can
falsify it (`flow/implement.md`): HTTP black-box (`curl` status + content) by default, headless Lightpanda
(`lightpanda fetch --dump markdown`) for JS-rendered behaviour, and a `browse` screenshot pair (same route and viewport,
attached to the PR) only when the AC itself is visual — no proof at the tier the AC needs, no tick. Do not deploy, do not close out. Say "next: sdlc-deploy or
sdlc-maintain, if you want it".

## Preconditions

1. `~/.agent/bin/plan-check <plan>` exits 0. No approved plan, no dispatch — the plan phase owns that work.
2. Units are disjoint and each gate has been seen red. `plan-check` enforces the first; read the plan for the
   second.

## Repo-specific rules

- **A Claude seat gets a self-contained brief.** A Claude Code tab cannot read these skills, so its brief carries
  the task, the files, the proof table and what to answer.
- **The brief template** is `~/.agent/templates/worker-brief.md`.
- **Reaching the advisor and reviewer tabs** is `herdr-protocol.md` beside this file: `hc` commands, tab names,
  how to wait.
- **Route each unit by its kind before sizing it** (`whats-next` step 7 tags every row): only `code` becomes a
  unit with a worker and a gate, and so does `housekeeping` (litter, a stale `STATE.md`, a lying doc) — it is a unit
  in the **same** plan, usually done by the session, gated by a count that goes to zero. It is never a side channel:
  work done off the plan is work nobody approved and nothing proves. `deploy` → `flow/deploy.md` + a `<plan>.deploy.md`, human hands. `decision` → the
  human's word or one advisor call, in the log. `message` → written in the session, read by the human before it is
  sent. `custody` → a named person signs; an agent that "prepares" it has done nothing. A plan that arrives with a
  deploy act as a unit is a plan defect: send it back, do not dispatch a worker at something no diff can close.
- **State after every unit that lands.** Three lines, one per surface, before the next dispatch: the plan's log
  (`plan-check --log <plan> implement done u<n> "<gate line>"`), `~/.agent/STATE.md`'s *Where we are* and
  *Last 3 decisions* edited in place (max 30 lines), and the PR body's AC box ticked with `covered:` / `not
  covered:`. A unit with no log line is indistinguishable from one that never ran.
- **Each check runs once, by one seat**: worker = narrow gate + one whole-diff revert; Verifier = full suite
  once per wave; reviewer = narrow re-runs + per-finding mutation probes. A fix bundle caps at ~3 findings or one
  file cluster per worker — more findings means more parallel fix workers.
- **Resume before relaunch**: a stopped worker is resumed by id with the failing line; a fresh twin re-reads
  ~50k tokens to fix one test.
- **A reviewer's verdict is a second dispatch, not a conversation**: each finding re-enters as a unit
  (files, a gate that fails if the fix is reverted, a worker). The main session does not fix findings
  itself; only a `SHIP with nits` wording nit is edited inline.
- **The main session is a foreman**: it writes the plan, hands out units, and reads **gate lines**. It does not
  implement and does not read diffs — the Verifier seat (`muse-ember-1.1`) re-runs every gate and returns the
  lines. A main session that edits code is the step failing, not diligence (`flow/implement.md` step 5).
- **The fan-out contract** — disjoint file sets, waves of 3–5 (surgery and port never below 3 workers — port runs
  3–4; shallow fix and tests 1–2 by scope), serial merge, the auditor re-running each wave's
  gates — is `docs/FINDINGS.md` workflow 3. The flow file implements it; this file does not restate it.

## Merge

The plan's `Merge:` field decides.

- `Merge: human` (default): fill the AC checklist, hand the PR back, stop.
- `Merge: reviewer if every AC is proven`: the reviewer seat re-runs every gate itself and pastes the transcript,
  then merges only if nothing is unproven and the diff stayed inside the plan's file sets.
- `Merge: reviewer` is on probation: keep plans at `human` until five reviewer transcripts have caught something
  the human missed. `plan-check` warns while it is granted.

## Never

- Dispatch without a plan that passes `plan-check`.
- Merge when the plan says `Merge: human`.
- Widen scope in a unit, or dispatch two units that share a file.
- Leave a PR with nobody told about it. No reviewer tab: say so and leave the brief, never spawn one.
