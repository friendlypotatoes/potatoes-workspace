---
name: sdlc-plan
description: Write the plan artifact before any work starts — the frozen intent, the disjoint units, the gates, the acceptance criteria. The procedure is ~/.agent/flow/plan.md and the schema is ~/.agent/templates/plan.md; the result is validated by ~/.agent/bin/plan-check. Use when the user says "plan this", "write the plan", "break this down", "make a plan for", or hands over an ask that cannot be done in one obvious step. It does not do the work, and it does not design.
---

# sdlc-plan

Reads: the ask or card · `~/.agent/templates/plan.md` · `~/.agent/models.md` · `~/.agent/flow/plan.md` · the code
it touches · `~/.pi/agent/AGENTS.md`
Writes: `docs/plans/<yyyy-mm-dd>-<slug>.md` and its `.log.md`, committed on a `chore/plan-<slug>` branch in the
repo the work lives in. Date first: `ls` is an index too.
Then: stop. Do not design, do not dispatch. Say "next: sdlc-grill (optional, before approval), sdlc-design (optional) or sdlc-implement, if you want it".

## Preconditions

- An ask from the human, a card, or an issue. An ambiguous ask is not a plan: name the ambiguity and stop.
- **A scope.** How many items this plan covers is the human's word, not yours: "the top three", "all ten",
  "just the revoke". Ten items is one plan with ten units — not ten plans, which would be ten approval gates for
  work nobody has read. No stated scope means ask for it; do not pick the narrowest one and call it a plan.
- The work needs more than one obvious step. One-line work needs no plan; say so and let the session do it.

## The four decisions this skill makes

1. **`Type:`** — bug, feature, refactor, improvement, chore. It decides the evidence, never the phase.
2. **`Units:`** — split by file set, never by stage of work. Same file in two units means one unit.
3. **`Gates:`** — the command that must fail now and pass later, with its expected result line. Run it once and
   record the red line.
4. **`Acceptance:`** — observable outcomes, each with a `proof:`: a unit gate, `human — <where>`, or
   `not verified — <why>`. The last two block merge unless the plan carries a waiver, and **a waiver is
   the human's word, never yours** — leave `Waivers: none`, keep the warning, and ask for it by name.
   An AC must be **true at the PR head, before merge, provable by one person alone from the checkout**: a
   `uN gate`, or a screen (`human — /route at 1280x800`). Nothing else. `production needs tag v0.4.0`, a
   staging install, a CTO's click, a customer's reply — all of those exist only after the merge or by
   someone else's hand, so an AC naming one is decoration on a decision already taken. They are deploy
   steps in `<plan>.deploy.md`, and `plan-check` errors on them here.

## Exit gate

`~/.agent/bin/plan-check <file>` exits 0, and the plan is approved — by the human, or by the 2-hour veto window
running out with no objection. Only then does anything dispatch.

## Never

- No code, no branch, no PR, no dispatch.
- Never put steps, sources, seat lists or model names in the plan.
- Never edit an approved plan. A correction is `<slug>-v2.md` with `Superseded by` on the old one.
- Never grant a waiver on the human's behalf, and never leave the plan uncommitted on a branch you did not
  create: an uncommitted plan on someone else's branch is a draft that vanishes with the next checkout.
