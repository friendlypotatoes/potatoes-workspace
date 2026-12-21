# companion/ — the public ~/.agent bundle

The `sdlc-*` skills are triggers: they point at procedure files, templates, a plan validator
and a seats table under `~/.agent/`. This directory is the portable copy of that bundle so the
library runs on a machine that has never seen the owner's private companion repo.

```
flow/                  plan, design, implement, review, deploy, maintain procedures
templates/             plan + deploy schemas, worker/reviewer briefs
bin/plan-check         the plan validator (self-contained python3, no network)
models.example.md      seat table skeleton — copy to ~/.agent/models.md and fill in
STATE.example.md       session-state skeleton — copy to ~/.agent/STATE.md and fill in
```

Install with `bash scripts/install.sh` (see the repo README). It copies only files that are
missing at the target — your `STATE.md`, filled `models.md`, projects and secrets are never
overwritten.

**Source of truth:** the owner's live `~/.agent`. After editing a flow file there, run
`bash scripts/sync-companion.sh` to refresh this bundle. `models.md` and `STATE.md` are
deliberately never synced — only the `.example` skeletons ship.
