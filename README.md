# potatoes-workspace

My agent workspace: the skills I use, the workflow they follow, and the knowledge bundle that keeps
them honest. The solid ground is [docs/FINDINGS.md](docs/FINDINGS.md) — the methods, theories and
facts from the "Findings Workflows Best Practice" conversation (12 Nov 2026). Everything here traces
back to it.

> **The `sdlc-*` skills need the companion bundle at `~/.agent`** (flow files, templates, the plan
> validator, a seats table). The public copy ships in [`companion/`](companion/README.md) — run
> `bash scripts/install.sh` once, fill in your models in `~/.agent/models.md`, and everything runs.
> The owner's live state/prices stay in the private `agent-states` repo and are never shipped or
> overwritten. The daily-loop and reading skills (`whats-next`, `day-start`, `docs-sync`, the
> atam/verdict/ambiguous trio, `clickup-work`, `handoff`, `overnight-queue`) work standalone.

## Quickstart (5 minutes)

```sh
git clone https://github.com/friendlypotatoes/potatoes-workspace.git
cd potatoes-workspace
bash scripts/install.sh          # companion bundle into ~/.agent (missing files only)
# edit ~/.agent/models.md: replace the <provider>/<model> placeholders with yours
bash scripts/doctor.sh --fix   # symlinks the skills for Claude Code; verifies the machine
pi install git:github.com/friendlypotatoes/potatoes-workspace   # or copy a skill folder by hand
```

Then ask your agent "what's next?" or "day-start". Small work takes the XS/S path in `sdlc-plan`
(no plan artifact for XS); the full plan → implement → review ladder is only for work that needs it.
A worked miniature is in [docs/examples/small-plan.md](docs/examples/small-plan.md);
tested versions are in [docs/compat.md](docs/compat.md).

## What is here

| Path | What it is |
|---|---|
| `skills/` | The skills I created ([index](skills/README.md)). Copy a folder into your agent's skills dir to use one. |
| `docs/FINDINGS.md` | The solid ground: how the work happens, the verdict, 2026 practice as researched, the adopted workflows. |
| `docs/workflows/` | The daily loops: [release](docs/workflows/release.md), [morning](docs/workflows/morning-loop.md), [evening](docs/workflows/evening-loop.md). |
| `knowledge/` | OKF v0.2 bundle: the workflows as attested templates, compiled by `scripts/okf.mjs`. |
| `companion/` | The public `~/.agent` bundle: `sdlc-*` flow files, templates, `plan-check`, example models/STATE. Installed by `scripts/install.sh`. |
| `scripts/` | `okf.mjs` (OKF compiler), `check-skills.sh` + `check-public.sh` (guards), `doctor.sh` (machine check), `install.sh`, `sync-companion.sh`, `pool.sh` + `coordinator.sh` (foreman pool). |
| `.agents/` | Shared agent material: the append-only decision log (`adr/`) and the conventions any harness reads. |
| `CLAUDE.md` | The rules for agents ([AGENTS.md](AGENTS.md) symlinks it — one source). |
| `.github/` | Issue templates (bug, config, idea) and the Release workflow — the workflows start with the release. |

## The OKF templates

`knowledge/templates/*.md` are [OKF v0.2](knowledge/README.md) templates: frontmatter plus a
`# Computation` block, human-verified with a `stale_after` date. The compiler generates
`knowledge/generated/answer-templates.json`, one way:

```sh
npm ci
node scripts/okf.mjs          # generate
node scripts/okf.mjs --check  # fail if the generated file is stale
```

A template without a human `verified` entry, or past its `stale_after` date, compiles with
`resolvable = false`. An agent never verifies.

## Checks

```sh
npm run check   # OKF templates + skill library + public-repo guard
npm test        # OKF compiler tests
bash scripts/doctor.sh   # this machine: pi package, Claude links, companion repo
```

These are the done gate (docs/FINDINGS.md, workflow 2). They run in the Release workflow before
anything publishes.

## Releasing

The Release workflow comes first: everything versioned goes out through it — an app, a package, or
the repo's own version. See [docs/workflows/release.md](docs/workflows/release.md).

```sh
git tag v<version> && git push origin v<version>
```

## License

MIT — see [LICENSE](LICENSE). If you redistribute a copy of any part of this repo, include the
copyright and permission notice from that file with it.

## Issues

Issues follow the templates: **bug** (a skill did the wrong thing in a real session), **idea** (a
change to an existing skill, grounded in a failure you saw), and **config** (what goes where instead
of an issue). One problem per issue, repro first.
