# Trigger routing examples

Realistic prompt → the skill that should load, and why not its nearest neighbour.
`scripts/check-skills.sh` fails if two skills claim the same quoted trigger phrase;
this file settles the near-misses prose cannot.

| Prompt | Loads | Not | Why |
|---|---|---|---|
| "what's next?" / "give me the picture" | `whats-next` | `day-start` | State of everything vs. start-of-day ritual |
| "start the day" | `day-start` | `whats-next` | Morning loop only; no inventory |
| "handoff" / "save state" | `handoff` | `day-start` | Writes STATE.md; day-start reads it |
| "queue work for tonight" | `overnight-queue` | `sdlc-implement` | Evening cards, not an approved plan |
| "plan this" / "break this down" | `sdlc-plan` | `whats-next` | Plan artifact, after whats-next picked the width |
| "grill this plan" | `sdlc-grill` | `sdlc-design`, `architecture-evaluation-atam` | A plan artifact, pre-approval, read-only verdict |
| "design this" / "how should this work" | `sdlc-design` | `sdlc-grill` | Produces a design doc; grill only judges a plan |
| "stress test this design" / "pre-mortem this plan" | `architecture-evaluation-atam` | `sdlc-grill` | Open-ended risk interrogation, not plan-shape check |
| "find the ambiguities" | `ambiguous-sweep` | `architecture-evaluation-atam` | Two-readings spots, settled one by one |
| "fan it out" / "run it in parallel" | `sdlc-implement` | `sdlc-plan` | Approved plan already exists |
| "review this PR" / "can this merge" | `sdlc-review` | verifier seat | Verdict + transcript, not just gate re-runs |
| "deploy this" / "push it to staging" | `sdlc-deploy` | `sdlc-review` | Shipped code, no PR to review |
| "close this out" | `sdlc-maintain` | `docs-sync` | After merge: AC audit + plan to done/ |
| "sync the docs" / "that decision was only in chat" | `docs-sync` | `sdlc-maintain`, `verdict-triage` | Moving knowledge to its owning doc; maintain is post-merge closeout |
| "file the findings from this verdict" | `verdict-triage` | `docs-sync` | Input is an evaluation verdict, needs sorting |
| "check the clickup" / "PROJECT-123 is still not done" | `clickup-work` | `whats-next` | Cards only when the user brings ClickUp |
| "where is this unclear?" (no verdict, no plan) | `ambiguous-sweep` | `docs-sync` | Sweep first; sync only rewrites settled wording |

Rules: a new skill adds rows here before it exists (see the admission rule in
`skills/README.md`); if a prompt fits two rows, the "why" column is the tiebreak,
and exact duplicate quoted phrases fail `npm run check`.
