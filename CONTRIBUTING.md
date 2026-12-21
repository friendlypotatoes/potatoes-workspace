# Contributing

One scope per pull request (the PR template has the shape). Contributions are accepted
under this repo's MIT license.

## Before you open anything

- **Bugs:** use the bug template — repro first, skill/script name, version or commit,
  harness and how you installed it. One problem per issue.
- **New skills:** see the admission rule in [`skills/README.md`](skills/README.md) — a
  real-session failure plus trigger examples in [`evals/triggers.md`](evals/triggers.md),
  otherwise extend the nearest existing skill.
- **Ideas:** a change to an existing skill, grounded in a failure you saw — not a wishlist.

## Rules that apply to every change

- **Roles, not names.** No personal identifiers, client names, internal repo names, emails
  or secrets in commits, PR text or docs (`scripts/check-public.sh` enforces most of this).
- **Keep hedges at their strength.** `docs/FINDINGS.md` is the source; if it says
  "directional", your change says "directional".
- **Never verify your own work.** Run the checks, paste the result lines, and let CI/a
  reviewer re-run them. "Tests pass" as prose is not evidence.
- **One home per fact.** Don't restate a rule where it already lives — link to it
  (see `CLAUDE.md` for the pattern).

## Checks

```sh
npm ci
npm run check        # OKF templates + skill library + public guard
npm test             # OKF compiler tests
bash scripts/doctor.sh
bash scripts/trial.sh   # clean-room install in a fresh HOME (also runs in CI)
```

All must pass; CI runs the same gate on every push and pull request.
