---
name: sdlc-design
description: Turn an approved plan into a design doc — the options, the decision, and the risks with the scenarios that would expose them. Optional — skip it when the plan sets Type chore or refactor, or says Design is not required. The procedure is ~/.agent/flow/design.md and the output is docs/design/<slug>.md. Use when the user says "design this", "how should this work", "what are the options", "what could break", or "grill this plan".
---

# sdlc-design

Reads: `docs/plans/<slug>.md` (approved) · `~/.agent/flow/design.md` · `~/.agent/models.md` · the code it touches
Writes: `docs/design/<slug>.md`, or an ADR when it changes a decision other work depends on.
Then: stop. Do not implement. Say "next: sdlc-implement, if you want it".

## Preconditions

- An approved plan. Designing before the intent is frozen designs the wrong thing.
- The plan does not say `Design: not required`. If it does, stop and say so in one line.

## Steps

1. Restate the problem in the plan's words. If yours disagree, the plan needs a `-v2`, not a better design.
2. Two or three real options. One option is a decision with an audience.
3. Per option: cost, what it makes hard later, and the interface or file it commits you to.
4. One grilling pass with `architecture-evaluation-atam`: 3–5 quality attributes, and the scenario that shows
   each failing. This is where the risk nobody raised gets found.
5. Risks, non-risks, and open questions — each open question with an owner.
6. The decision, and what would make you reverse it.

## Never

- No code, no branch, no PR.
- Never edit the plan; a correction is a `-v2`.
- Never design what the plan marked as needing no design.
