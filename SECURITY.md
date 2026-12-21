# Security policy

## Reporting a vulnerability

Please report privately: open a [GitHub security advisory](https://github.com/friendlypotatoes/potatoes-workspace/security/advisories/new)
on this repository. Do not open a public issue with exploit details, credentials, tokens,
private paths, or personal data — redact first, describe impact second.

What matters most here:

- `scripts/install.sh` must never overwrite a user's existing `~/.agent` files
  (state, models, secrets). A regression there is a security bug.
- `scripts/doctor.sh` is read-only unless given `--fix` (which only creates skill symlinks).
- Skills and scripts must not phone home, embed credentials, or name private clients/systems;
  `scripts/check-public.sh` guards the tree in CI.

## Supported versions

Only the latest release tag is supported. Please reproduce on `main` or the newest tag
before reporting; the bug template asks for version/commit and harness.
