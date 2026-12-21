# Compatibility

Tested combinations, and what is not claimed. The clean-room trial
(`bash scripts/trial.sh`) runs in CI on this list's Linux row; re-run it after
changing installers, `doctor.sh`, or `plan-check`.

| Piece | Tested | Notes |
|---|---|---|
| pi | 1.10.0 | Package install (`pi install git:...`) and local-path install both register the package; skills discovered from `skills/` by convention |
| Claude Code | 2.1.346 | Skills via symlinks into `~/.claude/skills/` (`doctor.sh --fix`) |
| Node.js | 22.x (CI + local 22.23.4) | Only needed for `scripts/okf.mjs` and checks |
| python3 | 3.14 local; CI system python3 | `companion/bin/plan-check` shebang is `#!/usr/bin/env python3`; no dependencies |
| OS | Linux x86_64 (local + GitHub ubuntu-latest CI) | Paths use `~`, `$HOME`, and `AGENT_HOME`; no OS-specific calls |
| Shell | bash | Scripts are POSIX-ish bash; `zsh` users: invoke as `bash scripts/...` |

## Not claimed

- **Windows native:** symlinks may need Developer Mode/admin (or use the copy
  fallback: copy a skill folder into your harness's skills directory). The
  companion installer itself is plain file copy and should work under Git Bash/WSL;
  untested there.
- **Other harnesses:** any harness that reads `SKILL.md` folders (frontmatter
  `name`/`description`) should work; only pi and Claude Code are tested.
- **Model providers:** seats in `models.example.md` are placeholders by design.
  Nothing here requires a specific provider or a subscription tier.
