---
name: sdlc-grill
description: Interrogate a plan artifact written by sdlc-plan before it is approved or dispatched — scope, units, gates, ACs, kinds, risks and unknowns, each challenged against the code it touches. One pass, read-only, verdict in the plan log, never an edit of the frozen plan. Use when the user says grill this plan, stress test this plan, what is wrong with this plan, check this plan before I approve it, or hands over a draft or approved plan for an advisor call. It does not write or fix the plan, and it is not a gate unless the user makes it one.
---

# sdlc-grill

Reads: the plan and its `.log.md` · `~/.agent/bin/plan-check` output · `~/.agent/models.md` (the Advisor row) · the
files the plan names, with two searches at most · `~/.pi/agent/AGENTS.md`
Writes: nothing except one log line per finding round
`~/.agent/bin/plan-check --log <plan> plan grill "<verdict> — <one line>"`. Never edits the plan: a serious finding
proposes `<slug>-v2.md`, a draft finding is handed back to the planner as a fix list.
Then: stop. Do not approve, do not dispatch, do not implement. Say "next: sdlc-plan fix, sdlc-design, or sdlc-implement, if you want it".

This is the skill form of `flow/plan.md` step 8 (the optional advisor call). One pass only. Silence after it is not
approval, and no dispatch waits on it unless the human said this grill must pass first.

## Preconditions

- A plan file that `plan-check` can parse. If it cannot, that is finding zero — report the validator output verbatim
  and stop.
- The plan's own words, not a summary of them. Grill the artifact, not the author's account of it.

## The grill — six passes, each must earn its findings

1. **Scope and Type.** Does the plan cover exactly the scope the human set, no more and no less? Does `Type:` match
   the evidence its ACs demand, or is a feature wearing a refactor's ACs, an improvement with no measured number?
   Anything out of scope that a unit quietly touches is a finding, named by file.
2. **Units and files.** Is every named file real at the cited path? Does any file appear in two units (a disjointness
   failure `plan-check` should already catch — if it does not, say so)? Can the units run in parallel, or is there a
   hidden shared file, generated artifact, or ordering the plan never states and a wave would collide on?
3. **Gates.** Does each gate fail now and pass later, and was it seen red with the line recorded? Would it still pass
   with the fix reverted — then it proves nothing. Is the expected line a command's output, or a hope ("works",
   "looks fine")? A gate nobody ran is a finding, not a detail.
4. **Acceptance.** Is every AC true at the PR head, before merge, provable by one person alone from the checkout — a
   unit gate or a named screen? An AC needing a tag, a deploy, staging, a credential, or another person's action is
   a deploy step misfiled as an AC. Is `not covered:` honest, and does anything material hide there? Is a waiver
   present, and is it the human's words with a date, never the plan's?
5. **Kinds and risks.** Is every unit `code` or `housekeeping`? A deploy act, a decision, a message, or a custody
   act dressed as a unit is a finding — wrong treatment, wrong seat. Then the breakage nobody listed: data the diff
   can destroy or expose, a rollback it removes, a contract other code builds against, load at ten times the size.
6. **Unknowns.** Every "unknown", "TBD", or unowned question needs a named owner and the cheapest check that settles
   it. An unknown with no owner is a wish, and it blocks nothing here — it is reported so the human can own it or
   drop it knowingly.

## Verdict — one of four, with the findings behind it

| Verdict | Means | Next |
|---|---|---|
| `READY` | no finding blocks approval or dispatch | the human approves; `sdlc-implement` may run |
| `READY-WITH-NITS` | wording, a log line, a doc mention — nothing a worker must redo | fix inline in the current step, no new grill round |
| `NOT-READY` | a finding in passes 1-5 that would waste a wave or prove false | fix list to the planner; a corrected draft, or `-v2` if approved |
| `STOP` | the plan cannot be made ready by editing — wrong scope, wrong Type, ACs only a deploy can prove | the human re-scopes; no dispatch until then |

Report findings as `pass — file:line or unit/AC id — what is wrong — the smallest check or edit that settles it`.
An empty pass is stated, not skipped. A finding you have not opened the file to confirm is dropped, not reported.

## Never

- Never edit the plan, its log beyond the one grill line, or `Reviewed:` — that is the planner's and the human's.
- Never approve, waive, dispatch, or implement. Grill is a critic, not an author and not a gate by default.
- Never re-grill in a loop: one pass, one verdict. A second grill is the human's call, on the corrected plan.
- Deep architecture risk (quality-attribute scenarios across a whole design) belongs to
  `architecture-evaluation-atam`; wording that admits two readings across many docs belongs to `ambiguous-sweep`.
  This skill stays on one plan.
