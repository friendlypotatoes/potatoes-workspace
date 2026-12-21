# Worked example: one small plan, end to end

A miniature of the artifact `sdlc-plan` writes (schema: `companion/templates/plan.md`),
for a size-S change: one unit, one file set, no open design choice. Names are illustrative;
the shape is the real one. A size-XS change would skip this file entirely.

---

# Plan: `--dry-run` for the companion installer

Status: approved
Phase: implement
Type: feature
Merge: human
Approve: human 2026-12-21
Reviewed: plan-check only (size S)
Waivers: none

Scope: this repo, base main. Out of scope: changing install targets or the sync direction.
Do not touch: `companion/` contents, `scripts/sync-companion.sh`.

## Units

### u1 — installer can preview without writing
- files: `scripts/install.sh`, `scripts/install.test.sh`
- goal: `--dry-run` prints would-install/keep lines and writes nothing
- gate: `bash scripts/install.test.sh` (must fail now: flag unknown)
- red 2026-12-21: `install.test.sh: --dry-run wrote to target (exit 1)`
- green: `install.test.sh: PASS (dry-run writes nothing; rerun keeps 13)`

## Acceptance

### AC1 — a user can preview an install
- proof: u1 gate
- covered: flag parsing, no-write guarantee, keep-vs-add reporting
- not covered: overwriting a differing user file (by design it never does — see `scripts/install.sh`)

---

Its `.log.md` grew one line per state change, never a rewrite:

```text
2026-12-21T04:52Z  plan       created      size S, one unit
2026-12-21T04:53Z  implement  dispatched   u1
2026-12-21T04:55Z  implement  u1-gate      PASS re-run by verifier
```

After merge, `sdlc-maintain` moves the pair to `docs/plans/done/`, writes the shipped
sha on the plan, and regenerates the index (`INDEX.md` active, `ARCHIVE.md` done).
A fresh session loads only: STATE probes, active index rows, this plan while active,
and the log tail — history stays reachable by sha, never wholesale.
