#!/usr/bin/env bash
# Coordinator daemon for the foreman pool: watches approved plans, spawns foreman sessions
# (headless, seeded from files) up to CAP, tracks live runs, and makes them visible.
# The reviewer is spawned per verdict by the coordinator/human via
# `bash scripts/pool.sh reviewer-seed <plan> <pr>` — never by a foreman.
#
#   bash scripts/coordinator.sh [--once] [plans-dir]   daemon loop (or single tick with --once)
#   bash scripts/coordinator.sh status [plans-dir]     running/done/queued table
#   bash scripts/coordinator.sh tail <plan>            last lines of a plan's foreman log
#   bash scripts/coordinator.sh stop                   stop all tracked foremen
#
# Env: POOL_CAP (default 2), POOL_INTERVAL (30s), POOL_RUNNER (default "pi -p"),
#      POOL_STATE_DIR (default ~/.local/state/potatoes-pool), POOL_STALE_MINUTES (30).
set -uo pipefail
cd "$(dirname "$0")/.."
CAP="${POOL_CAP:-2}"; INTERVAL="${POOL_INTERVAL:-30}"; STALE_MIN="${POOL_STALE_MINUTES:-30}"
RUNNER="${POOL_RUNNER:-pi -p}"
STATE="${POOL_STATE_DIR:-${XDG_STATE_HOME:-$HOME/.local/state}/potatoes-pool}"
mkdir -p "$STATE/logs"
RUNNING="$STATE/running.tsv"; DONE="$STATE/completed.tsv"; touch "$RUNNING" "$DONE"
SEED_DIR="${AGENT_HOME:-$HOME/.agent}/templates"; [ -f "$SEED_DIR/spawn-foreman.md" ] || SEED_DIR="companion/templates"
PC="$PWD/companion/bin/plan-check"; [ -x "$PC" ] || PC="${AGENT_HOME:-$HOME/.agent}/bin/plan-check"

logline() { [ -x "$PC" ] && "$PC" --log "$1" implement "$2" "$3" >/dev/null 2>&1 || true; }
now() { date +%s; }
slug() { basename "$1" .md; }

is_running() { awk -F'\t' -v p="$1" '$1==p{found=1} END{exit !found}' "$RUNNING"; }

reap() {
  local tmp="$STATE/running.tmp" plan pid started logf exitf code
  : > "$tmp"
  while IFS=$'\t' read -r plan pid started logf exitf; do
    [ -n "${plan:-}" ] || continue
    if [ -f "$exitf" ]; then
      code=$(cat "$exitf" 2>/dev/null || echo "?")
      printf '%s\t%s\t%s\t%s\n' "$plan" "$pid" "$code" "$logf" >> "$DONE"
      logline "$plan" pool-done "exit=$code log=$logf"
      echo "pool: done plan=$plan exit=$code log=$logf"
    else
      printf '%s\t%s\t%s\t%s\t%s\n' "$plan" "$pid" "$started" "$logf" "$exitf" >> "$tmp"
    fi
  done < "$RUNNING"
  mv "$tmp" "$RUNNING"
}

spawn_foreman() {
  local plan=$1 s logf exitf seed
  s=$(slug "$plan"); logf="$STATE/logs/$s-$(now).log"; exitf="$logf.exit"
  seed=$(sed "s#__PLAN__#$plan#" "$SEED_DIR/spawn-foreman.md")
  # shellcheck disable=SC2086 -- POOL_RUNNER is an intentional word list (e.g. "pi -p")
  ( $RUNNER "$seed" >"$logf" 2>&1; echo $? >"$exitf" ) &
  local pid=$!
  printf '%s\t%s\t%s\t%s\t%s\n' "$plan" "$pid" "$(now)" "$logf" "$exitf" >> "$RUNNING"
  logline "$plan" dispatched "foreman-pool pid=$pid log=$logf"
  echo "pool: spawned foreman plan=$plan pid=$pid log=$logf"
}

tick() {
  local dir=$1
  reap
  local running_now; running_now=$(grep -c . "$RUNNING" || true)
  POOL_CAP=$CAP bash scripts/pool.sh --dry-run "$dir" 2>/dev/null | while IFS= read -r line; do
    case "$line" in
      SPAWN*)
        plan=$(printf '%s' "$line" | sed 's/.*plan=\([^ ]*\).*/\1/')
        if is_running "$plan"; then continue; fi
        rc=$(grep -c . "$RUNNING" || true)
        if [ "$rc" -lt "$CAP" ]; then spawn_foreman "$plan"; else echo "pool: queued (cap) plan=$plan"; fi
        ;;
      BLOCKED*) echo "pool: $line" ;;
    esac
  done
  # stale runs: foreman alive but its log untouched too long
  local plan pid started logf exitf age
  while IFS=$'\t' read -r plan pid started logf exitf; do
    [ -n "${plan:-}" ] || continue
    if [ -f "$logf" ]; then
      age=$(( ($(now) - $(stat -c %Y "$logf" 2>/dev/null || stat -f %m "$logf" 2>/dev/null || echo 0)) / 60 ))
      [ "$age" -gt "$STALE_MIN" ] && echo "pool: WARN stale plan=$plan log untouched ${age}m (pid=$pid log=$logf)"
    fi
  done < "$RUNNING"
}

status() {
  local dir=${1:-docs/plans}
  echo "== running =="
  if [ -s "$RUNNING" ]; then
    while IFS=$'\t' read -r plan pid started logf exitf; do
      [ -n "${plan:-}" ] || continue
      echo "RUN  plan=$plan pid=$pid up=$(( ($(now)-started)/60 ))m log=$logf"
    done < "$RUNNING"
  else echo "(none)"; fi
  echo "== done (last 5) =="
  tail -5 "$DONE" 2>/dev/null || echo "(none)"
  echo "== planner =="
  POOL_CAP=$CAP bash scripts/pool.sh --dry-run "$dir" 2>/dev/null | grep -E '^(BLOCKED|QUEUED)' || echo "(nothing blocked/queued)"
}

cmd="${1:-run}"
case "$cmd" in
  status) status "${2:-docs/plans}"; exit 0;;
  tail)
    plan=$2; s=$(slug "$plan"); latest=$(ls -t "$STATE/logs/$s"-*.log 2>/dev/null | head -1)
    [ -n "$latest" ] || { echo "pool: no foreman log for $plan under $STATE/logs" >&2; exit 1; }
    echo "== $latest =="; tail -n "${3:-100}" "$latest";;
  stop)
    while IFS=$'\t' read -r plan pid started logf exitf; do
      [ -n "${pid:-}" ] && kill "$pid" 2>/dev/null && echo "pool: stopped plan=$plan pid=$pid"
    done < "$RUNNING"
    : > "$RUNNING";;
  --once)
    dir="${2:-docs/plans}"; tick "$dir"
    for _ in 1 2 3 4 5 6 7 8 9 10; do [ -s "$RUNNING" ] || break; sleep 1; reap; done
    status "$dir";;
  run|--dry-run)
    dir="${2:-docs/plans}"
    # single-instance lock when flock exists
    if command -v flock >/dev/null 2>&1; then exec 9>"$STATE/lock"; flock -n 9 || { echo "pool: another coordinator is running" >&2; exit 1; }; fi
    echo "pool: coordinator watching $dir cap=$CAP interval=${INTERVAL}s state=$STATE (Ctrl-C stops)"
    while true; do tick "$dir"; sleep "$INTERVAL"; done;;
  *) echo "usage: coordinator.sh [--once|status|tail|stop] [plans-dir|plan]" >&2; exit 2;;
esac
