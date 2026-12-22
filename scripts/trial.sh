#!/usr/bin/env bash
# Clean-room trial: follows the README quickstart in a fresh HOME and proves the
# installer + doctor + plan-check work with no pre-existing ~/.agent or ~/.claude.
# Also proves upgrade safety: user files (STATE.md, models.md, edited flow) survive reinstall.
# The pi-package line is expected to FAIL in a fresh HOME (no pi config there yet) and is
# reported, not fatal. Exit 1 on any other failure.
set -uo pipefail
cd "$(dirname "$0")/.."
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
fail=0
say() { echo "trial: $*"; }

# fresh clone (working tree, no .git needed beyond this checkout's files)
mkdir -p "$T/clone"
cp -R README.md LICENSE companion scripts skills docs knowledge evals "$T/clone/" 2>/dev/null
cd "$T/clone"

say "install into fresh HOME=$T"
HOME=$T bash scripts/install.sh >/dev/null || { say "FAIL installer"; fail=1; }
[ -x "$T/.agent/bin/plan-check" ] || { say "FAIL plan-check not installed executable"; fail=1; }
"$T/.agent/bin/plan-check" --self-test >/dev/null 2>&1 && say "plan-check self-test PASS" || { say "FAIL plan-check self-test"; fail=1; }

say "doctor --fix (Claude links)"
out=$(HOME=$T bash scripts/doctor.sh --fix 2>&1 || true)
n=$(printf '%s\n' "$out" | grep -c "^OK   claude skill")
[ "$n" = "16" ] && say "16 claude skills linked" || { say "FAIL expected 16 linked skills, got $n"; fail=1; }
bad=$(printf '%s\n' "$out" | grep "^FAIL" | grep -v "pi package" || true)
[ -z "$bad" ] && say "no FAIL lines besides pi-package (expected in fresh HOME)" || { say "FAIL doctor lines:"; printf '%s\n' "$bad"; fail=1; }

say "upgrade preservation (sentinel user files)"
printf 'SENTINEL STATE\n' > "$T/.agent/STATE.md"
sed 's/<provider>\/<[^>]*>/acme\/test-model/g' "$T/.agent/models.md" > "$T/.agent/models.md.tmp" && mv "$T/.agent/models.md.tmp" "$T/.agent/models.md"
printf '\nSENTINEL EDIT\n' >> "$T/.agent/flow/plan.md"
before=$(sha256sum "$T/.agent/STATE.md" "$T/.agent/models.md" "$T/.agent/flow/plan.md" | sha256sum)
HOME=$T bash scripts/install.sh >/dev/null || { say "FAIL reinstall"; fail=1; }
after=$(sha256sum "$T/.agent/STATE.md" "$T/.agent/models.md" "$T/.agent/flow/plan.md" | sha256sum)
[ "$before" = "$after" ] && say "user files byte-identical after reinstall" || { say "FAIL user files changed on reinstall"; fail=1; }

say "pool planner (disjoint / blocked / cap)"
mkdir -p "$T/plans"
printf 'Status: approved\n- u1 | files: a.ts, b.ts | goal: x\n' > "$T/plans/a.md"
printf 'Status: approved\n- u1 | files: c.ts | goal: y\n' > "$T/plans/b.md"
printf 'Status: approved\n- u1 | files: a.ts | goal: z\n' > "$T/plans/c.md"
printf 'Status: approved\n- u1 | files: e.ts | goal: w\n' > "$T/plans/e.md"
pout=$(POOL_CAP=2 bash scripts/pool.sh --dry-run "$T/plans" 2>&1)
ns=$(printf '%s\n' "$pout" | grep -c '^SPAWN' || true)
nb=$(printf '%s\n' "$pout" | grep -c 'BLOCKED.*overlap' || true)
nq=$(printf '%s\n' "$pout" | grep -c 'QUEUED.*cap' || true)
[ "$ns" = 2 ] && [ "$nb" = 1 ] && [ "$nq" = 1 ] && say "pool: 2 SPAWN, 1 BLOCKED(overlap), 1 QUEUED(cap)" || { say "FAIL pool planner:"; printf '%s\n' "$pout"; fail=1; }

say "coordinator --once (fake runner, live tracking)"
cout=$(POOL_RUNNER=true POOL_STATE_DIR="$T/poolstate" POOL_CAP=2 bash scripts/coordinator.sh --once "$T/plans" 2>&1)
ndone=$(grep -c . "$T/poolstate/completed.tsv" 2>/dev/null || true)
grep -q "foreman-pool" "$T/plans/a.log.md" 2>/dev/null && clog=1 || clog=0
[ "$ndone" = 2 ] && [ "$clog" = 1 ] && say "coordinator: 2 foremen completed, dispatched/pool-done logged" || { say "FAIL coordinator:"; printf '%s\n' "$cout"; fail=1; }

[ "$fail" = 0 ] && echo "TRIAL PASS" || echo "TRIAL FAIL"
exit $fail
