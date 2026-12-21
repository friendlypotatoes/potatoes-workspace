#!/usr/bin/env bash
# Install the public companion bundle into ${AGENT_HOME:-~/.agent}.
# Copies only missing files — an existing STATE.md, models.md, flow file or secret is never
# overwritten (a differing file is reported as kept). Safe to re-run.
#   bash scripts/install.sh [--dry-run]
set -uo pipefail
cd "$(dirname "$0")/.."
dry=0; [ "${1:-}" = "--dry-run" ] && dry=1
target="${AGENT_HOME:-$HOME/.agent}"
installed=0; kept=0

put() { # src dest [executable]
  local src=$1 dest=$2
  if [ -e "$dest" ]; then echo "keep   ${dest#"$HOME"/} (yours)"; kept=$((kept+1)); return; fi
  if [ "$dry" = 1 ]; then echo "would  install ${dest#"$HOME"/}"; installed=$((installed+1)); return; fi
  mkdir -p "$(dirname "$dest")"; cp "$src" "$dest"; [ "${3:-}" = "x" ] && chmod +x "$dest"
  echo "added  ${dest#"$HOME"/}"; installed=$((installed+1))
}

if [ "$dry" = 0 ]; then mkdir -p "$target/flow" "$target/templates" "$target/bin" "$target/projects" "$target/night-queue"; fi
for f in companion/flow/*.md; do put "$f" "$target/flow/$(basename "$f")"; done
for f in companion/templates/*.md; do put "$f" "$target/templates/$(basename "$f")"; done
put companion/bin/plan-check "$target/bin/plan-check" x
put companion/models.example.md "$target/models.md"
put companion/STATE.example.md "$target/STATE.md"
echo "---"
echo "$installed installed, $kept kept (target: $target)"
[ "$dry" = 0 ] && echo "Next: fill in $target/models.md, then run: bash scripts/doctor.sh"
exit 0
