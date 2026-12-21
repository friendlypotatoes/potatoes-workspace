# Phase: plan

Produces the plan artifact. Nothing is dispatched from chat; only from an approved plan.

**Scope is the human's, and it is one plan.** A ranked list — `whats-next`, a backlog sweep, a card queue — is
not a set of plans, and the number of items in it is not the number of plan files. The human says how much of
the list this plan covers: "the top 3", "all ten", "just the revoke". One plan covers exactly that scope, with a
unit (or a small cluster of units) per item, and its size is whatever the scope needs — ten items is a ten-unit
plan, not ten plans and not a refusal for being wide. What the plan owes a wide scope is per-unit `files:`,
`gate:` and an AC that says what a person can see at the end; what it does not do is quietly narrow the ask.
Never write one plan per item on your own initiative: that is not a bigger plan, it is several approval gates,
several logs and several `-v2` corrections later.

Reads: the ask or card, `~/.agent/templates/plan.md`, `~/.agent/models.md`, the code it touches,
`~/.pi/agent/AGENTS.md`
Writes: `docs/plans/<slug>.md` and its `.log.md`, committed on a branch off the base with `chore/plan-<slug>`,
validated by `~/.agent/bin/plan-check`, moved to `docs/plans/done/` once shipped. An uncommitted plan on someone
else's branch is not a plan, it is a draft that will vanish.
Then: stop. Do not design, do not implement, do not dispatch. Say "next: sdlc-design or sdlc-implement, if you want it".
Log: after every state change, append one line with
`~/.agent/bin/plan-check --log <plan> <phase> <event> [note]`. It writes `<plan>.log.md` beside the plan;
the plan itself is never edited, and `--index` shows the last event.

## Preconditions

- An ask from the human, or a card, or an issue. If the ask is ambiguous, stop and name the ambiguity.
- `~/.agent/templates/plan.md` open beside you. The schema is not negotiable; extra fields are ignored.
- If the work is small enough that the plan fits in three lines, say so and still write the file.

## Steps

0. **Set `Type:` first, because it decides what the ACs must look like.**

   | Type | What it forces | Design? |
   | --- | --- | --- |
   | `bug` | a gate that reproduces the bug and was seen red before the fix; the AC is "the reproduction no longer reproduces" | only if the cause is unclear |
   | `feature` | ACs from the ask or PRD, each an observable outcome; a new gate when no existing check covers it | yes, when there is more than one unit or a new interface |
   | `refactor` | ACs say "behaviour unchanged"; the same suite must be green before and after. An AC that describes new behaviour means it is a feature | no |
   | `improvement` | needs a measured before/after number as the AC; without a number it is a chore | no |
   | `chore` | no new ACs beyond "existing checks still green"; dependency bumps, mechanical moves, ports | no |

   Type never picks the phase; `Phase:` does that. Type decides the evidence.

1. Read the code the plan will touch, with two searches at most. Do not survey the repository.
2. Write the outcome in one line. If you cannot, the ask is not ready.
3. Split into units by file set, never by phase of work. Same file in two units means one unit. One `### uN`
   heading per unit, with `- files:`, `- goal:`, `- gate:`, and the gate's `- red <date>:` and `- green:` lines
   beneath it — a reader must be able to follow one unit top to bottom.
4. Give every unit a gate: the command that must fail now and pass later. Run it once and record the red line;
   a gate never seen red is not a gate.
5. Write the ACs as observable outcomes a person could check. One `### ACN` heading each, with `- proof:`,
   `- covered:` and `- not covered:` beneath it. Use `human` and `not verified` honestly; they are legal, and
   they block merge unless waived.
   **A waiver is the human's word, never the plan's.** Leave `Waivers: none` and the `plan-check` warning
   standing, and phrase the ask instead: "AC3 is a doc-reading proof; say 'waive AC3' and I will record it."
   Only the human's reply may turn into `Waivers: AC3 accepted (<date>, <reason>)`.
6. Name what is out of scope and what must not be touched. Both save you a review comment later. If `docs/` is
   off-limits, write `docs/ except docs/plans/<this slug>` — otherwise the plan forbids its own home.
7. Run `plan-check <file>`. Fix what it reports. Then let the 2-hour veto window run.
8. **Optional: one grill** before approval — skill `sdlc-grill`, Advisor row in `models.md`. One read-only pass;
   the verdict is one log line, never a field in the plan. **Not a gate** unless the human makes it one: silence
   is not approval.
9. Set `Approve:` to what actually happened, and `Reviewed:` to the rung that ran (see `models.md`).

## Exit gate

`plan-check` PASS, and either `Approve: human <date>` or the veto window has passed with no objection.

## Output artifact

The plan file, named `docs/plans/<yyyy-mm-dd>-<slug>.md` — the creation date first, because `ls` is an index too
and `--index` reads that date without an extra field. Never edited afterwards: a correction is
`<yyyy-mm-dd>-<slug>-v2.md` with `Superseded by` on the old one. The one legal edit is the approval: `Status`,
`Approve`, `Reviewed` and `Waivers` flip once, the log records when. Units and ACs never change after approval.

A finished plan does not stay in `docs/plans/`: `sdlc-maintain` sets `Status: done` and `Sha: <merge sha>`, then
moves the file, its log, and its `.deploy.md` into `docs/plans/done/`. `plan-check` treats the mismatch as an error
in both directions — done in the live folder, or archived while still claiming draft. Approving a new plan moves the previous approved plan to `docs/plans/done/`.

## Never

- Do not dispatch, spawn or brief a worker from this phase.
- **An AC is true at the PR head, before merge, provable by one person alone in the checkout** — a gate or a
  screen. Detail in `templates/plan.md`; `plan-check` errors on anything later or social.
- Do not put steps, sources, seat lists or model names in the plan.
- Do not write a plan for work nobody asked for.
