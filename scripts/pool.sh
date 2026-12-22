#!/usr/bin/env bash
# Foreman pool planner/launcher. The coordinator (human, thin main, or this script) assigns
# approved plans to foreman+reviewer pairs: pairs = min(file-disjoint approved plans, CAP).
#   bash scripts/pool.sh [--dry-run|--spawn] [plans-dir]     (default: dry-run, docs/plans)
#   bash scripts/pool.sh reviewer-seed <plan.md> <pr>        (print reviewer seed from files)
# --spawn runs each foreman seed headless in parallel (${POOL_RUNNER:-pi -p}); dry-run is the
# default and the only mode CI exercises. The reviewer is never spawned here per-plan; its seed
# is generated per verdict by `reviewer-seed` and launched by the coordinator.
set -uo pipefail
cd "$(dirname "$0")/.."
CAP="${POOL_CAP:-2}"
SEED_DIR="${AGENT_HOME:-$HOME/.agent}/templates"
[ -f "$SEED_DIR/spawn-foreman.md" ] || SEED_DIR="companion/templates"

if [ "${1:-}" = "reviewer-seed" ]; then
  plan=$2; pr=$3; log="${plan%.md}.log.md"
  awk -v plan="$plan" -v pr="$pr" -v logf="$log" '
    BEGIN {
      print "You are the reviewer for one PR, spawned fresh by the coordinator from files only."
      print "Plan:", plan, " PR:", pr, "\n"
      print "## Plan (first 40 lines)"
      n=0; while ((getline line < plan) > 0 && n < 40) { print line; n++ }
      close(plan)
      print "\n## Log tail (latest last)"
      cmd = "tail -20 " logf " 2>/dev/null"; while ((cmd | getline line) > 0) print line; close(cmd)
      print "\n## Gate lines claimed"
      cmd2 = "grep -h \"gate:\" " plan; while ((cmd2 | getline line) > 0) print line; close(cmd2)
      print "\nWork ~/.agent/flow/review.md against the PR diff. Read-only: no edit, no commit, no fix."
      print "Log the verdict with its transcript, then exit."
    }'
  exit 0
fi

mode=dry; [ "${1:-}" = "--spawn" ] && mode=spawn
dir="${2:-docs/plans}"; [ "${1:-}" = "--dry-run" ] && dir="${2:-docs/plans}"
[ -d "$dir" ] || { echo "pool: no plans dir: $dir" >&2; exit 1; }

declare -A owner=()
spawned=0; pids=""
for plan in "$dir"/*.md; do
  [ -e "$plan" ] || continue
  case "$(basename "$plan")" in INDEX.md|ARCHIVE.md|*.log.md) continue;; esac
  status=$(grep -m1 '^Status:' "$plan" | sed 's/Status:[[:space:]]*//' | awk '{print $1}')
  [ "$status" = "approved" ] || continue
  files=$(grep -h 'files:' "$plan" | sed 's/.*files://; s/|.*//' | tr ',`' ' ' | tr -s ' \t' '\n' | grep -v '^$' | sort -u | tr '\n' ' ')
  [ -n "${files// }" ] || { echo "BLOCKED plan=$plan reason=no-files"; continue; }
  hit=""
  for f in $files; do [ -n "${owner[$f]:-}" ] && { hit=$f; break; }; done
  if [ -n "$hit" ]; then echo "BLOCKED plan=$plan reason=overlap:${owner[$hit]} file=$hit"; continue; fi
  if [ "$spawned" -ge "$CAP" ]; then echo "QUEUED plan=$plan reason=cap file=none"; continue; fi
  for f in $files; do owner[$f]=$plan; done
  spawned=$((spawned+1))
  echo "SPAWN plan=$plan files=$files"
  if [ "$mode" = spawn ]; then
    seed=$(sed "s#__PLAN__#$plan#" "$SEED_DIR/spawn-foreman.md")
    ${POOL_RUNNER:-pi -p} "$seed" > "/tmp/pool-$(basename "$plan" .md).log" 2>&1 &
    pids="$pids $!"
  fi
done
echo "pool: $spawned pair(s) at cap $CAP (dir=$dir mode=$mode)"
if [ "$mode" = spawn ] && [ -n "$pids" ]; then wait $pids; echo "pool: foremen exited"; fi
exit 0
