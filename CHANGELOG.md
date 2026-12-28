# Changelog

Releases use generated notes from the git tag; this file keeps the human summary per version.

## Unreleased

- PR template gains an Evidence section (tiered proof, artefact path or explicit n/a);
  the review flow refuses a verdict when the section is missing.

- Foreman pool: a coordinator spawns paired foreman+reviewer sessions per approved plan
  (sized by file-disjoint plans, cap 2/repo), seeded from files per wave/verdict — never from
  the foreman's context. `scripts/pool.sh` plans spawns (`SPAWN`/`BLOCKED`/`QUEUED`) and
  generates reviewer seeds from files. `scripts/coordinator.sh` is the daemon form: watches
  approved plans, spawns pairs to cap, tracks live foreman logs (`status`/`tail`/`stop`).
  `docs/coordinator.md` documents foreground/tmux/systemd running modes.

## 1.0.0 - 2026-12-21

First stable release: the library is now usable by anyone, not just the owner's machines.
Skill names and trigger phrases are frozen for 1.x; renames/removals go through an ADR with a
deprecation note.

- Standalone companion bundle (`companion/`): public flow files, templates and `plan-check` ship in
  this repo, installed into `~/.agent` by `scripts/install.sh` (missing files only, never
  overwrites). `models.example.md` + `STATE.example.md` replace the private originals for new users;
  `scripts/sync-companion.sh` refreshes the bundle from the owner's live `~/.agent`.
- Stranger-facing docs: README quickstart, worked example plan (`docs/examples/small-plan.md`),
  `CONTRIBUTING.md`, `SECURITY.md`; `package.json` gains a `license` field and the READMEs state
  the MIT redistribution notice.
- Clean-room trial (`scripts/trial.sh`, also in CI): fresh-HOME install, 16 Claude links,
  plan-check self-test, and byte-identical user files after reinstall. Compatibility table in
  `docs/compat.md`.

## 0.2.0 - 2026-12-21

- `scripts/doctor.sh`: reports whether this machine sees the workspace (pi package, Claude skill
  links, private companion); `--fix` creates missing skill symlinks.
- `evals/triggers.md` settles skill-routing near-misses; `check-skills.sh` now fails when two skills
  claim the same quoted trigger phrase (collisions de-claimed in `sdlc-maintain`, `sdlc-design`,
  `verdict-triage`).
- `scripts/check-public.sh`: brands, emails, IPs and secret-shaped strings guarded across the whole
  repo, not just `skills/`; `package.json` carries a semver version and CI fails a tag/version mismatch.
- Plan lifecycle bounded: retention rules in `sdlc-maintain` (active ≤3, abandoned drafts deleted,
  done plans expire via their archive row + sha) and a context budget in `sdlc-plan` (hot/warm/cold
  loading). The companion `plan-check --index` now writes active rows to `INDEX.md` and done rows to
  `ARCHIVE.md`.
- Worker and Verifier seat defaults named in `overnight-queue`/`sdlc-implement` move to
  `muse-ember-1.1` at medium effort.

## 0.1.0 - 2026-12-12

- Initial contents: the skill library, docs/FINDINGS.md (the solid ground from the Findings Workflows
  Best Practice conversation), the workflow docs, the OKF v0.2 bundle and compiler, the issue
  templates (bug, config, idea), and the Release workflow.
- `.agents/` with the append-only decision log; `AGENTS.md` now symlinks `CLAUDE.md`
  so the rules have one source.
- Skills added: `whats-next`, `ambiguous-sweep`, `architecture-evaluation-atam`, `fan-out` (renamed
  `sdlc-implement` later; ADR 0006). The
  repo-specific sync skill became the general `docs-sync`; `clickup-work` gained the "progress" check
  step. ADR 0004 records the four additions.
- Skills made general for a public repo: no client names, repo names, folder ids or handles;
  `verdict-triage` no longer depends on files of another repository.
- `scripts/check-skills.sh` also checks that `skills/README.md` lists every skill folder.
- `sdlc-implement/herdr-protocol.md`: `hc wait` now has a timeout and a cap of 3 check-ins.
