# Release workflow

Pointer only — the loop's source is `knowledge/templates/release.md` (OKF template, attested);
the mechanic is `.github/workflows/release.yml`. Tag `v<major>.<minor>.<patch>` and push the tag:
the done gate runs on every push and PR, and publishing (the GitHub Release) happens on tags only,
after the gate passes. Edit the template or the workflow, not this file.
