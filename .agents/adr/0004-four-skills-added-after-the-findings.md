# Four skills added after the findings

Date: 2026-11-28. Status: proposed (the reason is for the repo owner to write).

## Context

`docs/FINDINGS.md` lists "More skills" under "Deferred deliberately": the value is in the daily
loop, not in more tooling. The idea issue template says a change must not contradict that file.

After the first commit, four skills were added to `skills/`: `whats-next`, `ambiguous-sweep`,
`architecture-evaluation-atam` and `fan-out`. None of them cites a workflow in `docs/FINDINGS.md`.
The repo-specific sync skill also became the general `docs-sync`, and `clickup-work` gained a
"progress" step.

## Decision

The four skills stay in `skills/`. `docs/FINDINGS.md` is human-curated and is not edited here, so
its deferral line still reads as written and now disagrees with the library.

The reason for adding them is not stated in the sources of this record. The owner adds it, or
amends `docs/FINDINGS.md`, or removes the skills; a later record supersedes this one.

## Consequence

The decision log is complete again, and the disagreement with `docs/FINDINGS.md` is on record
instead of silent. Until the owner closes it, a reader who trusts the findings file alone will
miss four skills.
