# fan-out became sdlc-implement

Date: 2026-12-12. Status: accepted.

## Context

ADR 0004 and the CHANGELOG list a `fan-out` skill. That folder no longer exists: the skill was
renamed to `sdlc-implement` when it became one phase of the sdlc-* set (plan, design, grill,
implement, review, deploy, maintain), and `herdr-protocol.md` moved with it. The old name survives
only in prose, which reads as a missing skill to anyone checking.

## Decision

`fan-out` is superseded by `sdlc-implement`; there is no `fan-out` folder and none is planned.
References in the CHANGELOG are corrected to the new name. The fan-out *contract* in
`docs/FINDINGS.md` (workflow 3) is unaffected — it names a contract, not a skill.

## Consequence

One name per skill. Anything still saying `fan-out` the skill is stale by definition.
