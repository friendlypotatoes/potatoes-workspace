#!/usr/bin/env bash
# Owner-only: refresh companion/ from the live ${AGENT_HOME:-~/.agent} bundle.
# Never syncs models.md or STATE.md — only the public procedure files ship.
set -euo pipefail
cd "$(dirname "$0")/.."
src="${AGENT_HOME:-$HOME/.agent}"
for f in flow/plan.md flow/design.md flow/implement.md flow/review.md flow/deploy.md flow/maintain.md \
         templates/plan.md templates/deploy.md templates/worker-brief.md templates/reviewer-brief.md \
         templates/spawn-foreman.md templates/spawn-reviewer.md; do
  cp "$src/$f" "companion/$f"; echo "synced $f"
done
cp "$src/bin/plan-check" companion/bin/plan-check; chmod +x companion/bin/plan-check
echo "synced bin/plan-check"
echo "Run: npm run check  (public guard scans companion/ too)"
