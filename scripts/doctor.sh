#!/usr/bin/env bash
# Does this machine see the workspace the way pi and Claude should?
#   bash scripts/doctor.sh          report only
#   bash scripts/doctor.sh --fix    also create missing Claude skill symlinks (safe only)
set -uo pipefail
cd "$(dirname "$0")/.."
fix=0; [ "${1:-}" = "--fix" ] && fix=1
fail=0
ok()   { echo "OK   $*"; }
warn() { echo "WARN $*"; }
bad()  { echo "FAIL $*"; fail=1; }

# pi package install
if grep -q "potatoes-workspace" ~/.pi/agent/settings.json 2>/dev/null; then ok "pi package potatoes-workspace installed"
else bad "pi package not in ~/.pi/agent/settings.json (pi install git:github.com/friendlypotatoes/potatoes-workspace)"; fi
[ -f ~/.pi/agent/agents/Verifier.md ] && ok "Verifier agent present" || warn "Verifier agent missing (~/.pi/agent/agents/Verifier.md)"

# Claude skills: symlinks into this repo
mkdir -p ~/.claude/skills
for d in skills/*/; do
  name=$(basename "$d"); link="$HOME/.claude/skills/$name"
  if [ -e "$link" ] && [ -f "$link/SKILL.md" ]; then ok "claude skill $name"
  elif [ "$fix" = 1 ] && [ ! -e "$link" ]; then ln -s "$PWD/skills/$name" "$link" && ok "claude skill $name (linked)"
  else bad "claude skill $name missing or unresolved: $link"; fi
done
[ -f ~/.claude/agents/review-lens.md ] && ok "review-lens agent present" || warn "review-lens agent missing (~/.claude/agents/review-lens.md)"
grep -q "pi/agent/AGENTS.md" ~/.claude/CLAUDE.md 2>/dev/null && ok "claude imports pi working rules" || warn "claude global rules do not import ~/.pi/agent/AGENTS.md"

# private companion (~/.agent): needed by the sdlc-* skills only
if [ -d ~/.agent ]; then
  ok "~/.agent companion present"
  for f in flow/plan.md flow/design.md flow/implement.md flow/review.md flow/deploy.md flow/maintain.md \
           templates/plan.md templates/deploy.md templates/worker-brief.md templates/reviewer-brief.md models.md; do
    [ -f "$HOME/.agent/$f" ] && ok "agent file $f" || bad "agent file missing: ~/.agent/$f"
  done
  [ -x ~/.agent/bin/plan-check ] && ok "plan-check executable" || bad "plan-check not executable: ~/.agent/bin/plan-check"
  if grep -q "<provider>" ~/.agent/models.md 2>/dev/null; then warn "models.md is still the unfilled example — replace <provider>/<model> placeholders"; else ok "models.md filled"; fi
else
  warn "~/.agent companion absent — daily-loop skills work, sdlc-* skills cannot run"
fi
[ "$fail" = 0 ] && echo "DOCTOR: all required pieces present." || echo "DOCTOR: failures above."
exit $fail
