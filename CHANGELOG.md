# Changelog

Releases use generated notes from the git tag; this file keeps the human summary per version.

## Unreleased

- Initial contents: the skill library, docs/FINDINGS.md (the solid ground from the Findings Workflows
  Best Practice conversation), the workflow docs, the OKF v0.2 bundle and compiler, the issue
  templates (bug, config, idea), and the Release workflow.
- `.agents/` with the append-only decision log (adr/0001-0003); `AGENTS.md` now symlinks `CLAUDE.md`
  so the rules have one source.
- Skills added: `whats-next`, `ambiguous-sweep`, `architecture-evaluation-atam`, `fan-out`. The
  repo-specific sync skill became the general `docs-sync`; `clickup-work` gained the "progress" check
  step. ADR 0004 records the four additions.
- Skills made general for a public repo: no client names, repo names, folder ids or handles;
  `verdict-triage` no longer depends on files of another repository.
- `scripts/check-skills.sh` also checks that `skills/README.md` lists every skill folder.
- `fan-out/herdr-protocol.md`: `hc wait` now has a timeout and a cap of 3 check-ins.
