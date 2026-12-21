# skills/ — the skill library

Skills I created and use every day. Each folder is one skill: `SKILL.md` plus whatever references,
scripts or templates it needs. Install the library as a package:
`pi install git:github.com/friendlypotatoes/potatoes-workspace`. For another harness, copy a folder into
its skills directory (e.g. `~/.claude/skills/` for Claude Code) — or run `bash scripts/doctor.sh --fix`
from a clone to symlink all 16 at once. The `sdlc-*` skills also need the companion bundle:
`bash scripts/install.sh` installs the public copy into `~/.agent` (never overwrites yours), then
fill in `~/.agent/models.md`.

## Daily loop (docs/FINDINGS.md, workflows 4–5)

| Skill | What it does |
|---|---|
| [day-start](day-start/SKILL.md) | The morning loop: state probe, triage the humans, pick 2–3 bets, set the guardrails. |
| [overnight-queue](overnight-queue/SKILL.md) | The evening loop: 1–3 contractor cards for overnight agents, each with a done gate. |
| [handoff](handoff/SKILL.md) | Writes `STATE.md` so the next session continues without asking. |

## Work

| Skill | What it does |
|---|---|
| [whats-next](whats-next/SKILL.md) | The state of everything — code, flows, bugs, PRs, cards, errors — weighted and banded, then a plan for the user to approve. |
| [architecture-evaluation-atam](architecture-evaluation-atam/SKILL.md) | Grills a design, plan or flow with ATAM vocabulary and produces the verdict report. |
| [verdict-triage](verdict-triage/SKILL.md) | Turn an evaluation's verdict into findings, decisions, tests and next actions. |
| [ambiguous-sweep](ambiguous-sweep/SKILL.md) | Finds the spots where two careful readers can both be right, and the smallest change that settles each. |
| [sdlc-plan](sdlc-plan/SKILL.md) | Write the plan artifact: frozen intent, disjoint units, gates seen red, acceptance criteria with proofs. Validated by `plan-check`. |
| [sdlc-grill](sdlc-grill/SKILL.md) | One read-only pass over a plan before approval or dispatch: scope, units, gates, ACs, kinds, risks, unknowns. Verdict in the plan log, never an edit. |
| [sdlc-design](sdlc-design/SKILL.md) | Optional: options, decision and risks before implementing. Grilled once with `architecture-evaluation-atam`. |
| [sdlc-implement](sdlc-implement/SKILL.md) | Run an approved plan to a PR, in waves when it is wide. The dispatch trigger; the procedure is `~/.agent/flow/implement.md`. |
| [sdlc-review](sdlc-review/SKILL.md) | Independent read of an open PR against its plan — re-runs every gate, judges correctness/safety/load, then merges or hands back. |
| [sdlc-deploy](sdlc-deploy/SKILL.md) | Window, pinned dump, rollback name, image actually live, cold-start restore, the business number. Humans hold the hands. |
| [sdlc-maintain](sdlc-maintain/SKILL.md) | Close out: audit the ACs, file what was learned into its one owner, move the plan to `done/`, regenerate the index. |
| [clickup-work](clickup-work/SKILL.md) | Card batches for morning triage: bugs, requests, tasks to done, QA re-checks. |
| [docs-sync](docs-sync/SKILL.md) | Moves what was learned in findings, chats and comments into the doc under `docs/` that owns it. |

Only skills I created live here. Skills from shared plugins or other authors are not republished in
this repo. Everything here is MIT licensed (repo-root `LICENSE`); if you redistribute a copy of a
skill folder, include that copyright and permission notice with it.

**Admission rule.** A new skill needs a real-session failure (an issue with a repro) and trigger
examples in [`../evals/triggers.md`](../evals/triggers.md). Otherwise extend the nearest existing
skill — the library is dense on purpose, and the value is in the daily loop, not in more skills.

`bash scripts/check-skills.sh` checks the library's structure: every skill has a `SKILL.md` with a
name and description, the name matches the folder, and no quoted trigger phrase is claimed by two
skills. `bash scripts/check-public.sh` guards the whole repo (brands, emails, IPs, secrets, version).
