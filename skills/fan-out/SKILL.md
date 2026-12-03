---
name: fan-out
description: Run an approved plan as waves of parallel workers. The procedure lives in ~/.agent/flow/implement.md; this skill is the trigger and the four repo-specific rules that go with it. Requires a plan file that passes ~/.agent/plan-check — no approved plan, no dispatch. Use when the user says "run this in parallel", "fan it out", "split this across agents", "work the wave", "use workers for this", or hands over a plan with more units than one session can carry.
---

# fan-out: dispatch only

This skill carries no procedure. The procedure is **`~/.agent/flow/implement.md`** — read it before the
first brief. Models, seats and prices are **`~/.agent/models.md`**; the plan schema is
**`~/.agent/templates/plan.md`**. Nothing of that is repeated here, on purpose: one rule, one owner.

## Preconditions

1. An approved plan: `~/.agent/bin/plan-check <plan> ` exits 0. If it fails, stop — the plan goes back to
   the plan phase, not to a worker.
2. The plan's units are disjoint and each carries a gate that has been seen red. `plan-check` enforces the
   first; only you can check the second by reading it.

## The four rules that stay in this repo

- **A Claude seat gets a self-contained brief.** A Claude Code tab cannot read this repo's skills, so its
  brief carries the task, the files, the proof table and what to answer. Never "see the fan-out skill".
- **The brief template** is `~/.agent/templates/worker-brief.md`. Five parts, nothing else.
- **Reaching the advisor and reviewer tabs** is `herdr-protocol.md` beside this file: `hc` commands, tab
  names, and how to wait. A dispatch that cannot reach its seats is not a dispatch.
- **The reviewer reads gate lines and diffs**, never a worker's summary of them, and pastes the transcript.
- **The fan-out contract** — disjoint file sets, waves of 3–5, serial merge, the auditor re-running after
  each wave — is `docs/FINDINGS.md` workflow 3. The implement flow implements it; this file does not restate
  it.

## Never

- Dispatch without a plan that passes `plan-check`.
- Merge to `main`, push to a server, or touch secrets and money. Those are the human's word.
