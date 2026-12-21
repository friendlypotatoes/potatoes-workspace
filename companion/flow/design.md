# Phase: design

Optional. An enhancement, an interface change, or a bug whose cause is not visible skips or needs this; the plan
says which. Unproven until a real job uses it.

Reads: `docs/plans/<slug>.md` (approved), `~/.agent/models.md`, the code it touches, `~/.pi/agent/AGENTS.md`
Writes: `docs/design/<slug>.md` (or an ADR when it changes a decision other work depends on)
Then: stop. Do not implement, do not deploy. Say "next: sdlc-implement, if you want it".
Log: after every state change, append one line with
`~/.agent/bin/plan-check --log <plan> <phase> <event> [note]`. It writes `<plan>.log.md` beside the plan;
the plan itself is never edited, and `--index` shows the last event.

## Preconditions

- An approved plan. A design without a frozen intent designs the wrong thing.
- The plan does not already say `Design: not required`. If it does, stop and say so in one line.

## Steps

1. State the problem in the plan's words, not yours. If they disagree, the plan is wrong: propose a `-v2`.
2. Write two or three real options. One option is a decision with an audience.
3. For each: what it costs, what it makes hard later, and the file or interface it commits you to.
4. Grill one pass, with `architecture-evaluation-atam`. Pick 3-5 quality attributes, and write the scenarios
   that would show each one failing. This is the step that finds the risk nobody raised.
5. Record the risks, non-risks and open questions. An open question needs an owner, or it is a wish.
6. Decide, and say what would make you reverse the decision.

## Exit gate

Options compared, a decision stated, risks written with their scenarios, open questions owned. And the plan is
still accurate: if it is not, `-v2` first.

## Output artifact

`docs/design/<slug>.md`: problem, options, decision, consequences, risks, open questions. Never an edit of the
plan.

## Never

- No code, no branch, no PR. This phase writes prose about a decision.
- Do not rewrite the plan. A correction is `<slug>-v2.md` with `Superseded by` on the old one.
- Do not design what the plan marked as needing no design.
