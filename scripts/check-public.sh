#!/usr/bin/env bash
# Public-repo guard for the whole tree (not just skills/): no brand names, emails,
# IP addresses, or secret-shaped strings in tracked files; package version is semver.
# The guard scripts themselves are excluded — they contain the patterns.
set -uo pipefail
cd "$(dirname "$0")/.."
fail=0
files=$(git ls-files 2>/dev/null || find . -path ./node_modules -prune -o -path ./.git -prune -o -type f -print)
check() { # label, extended-regex
  local label=$1 regex=$2 f out
  for f in $files; do
    case "$f" in
      scripts/check-public.sh|scripts/check-skills.sh|scripts/doctor.sh|package-lock.json) continue;;
    esac
    [ -f "$f" ] || continue
    out=$(grep -nIE "$regex" "$f" 2>/dev/null || true)
    if [ -n "$out" ]; then echo "FAIL $label in $f:"; printf '%s\n' "$out" | head -3; fail=1; fi
  done
}
check "brand name" 'ohara|molca|savior|inafood|pqm|pkt|lnd-|lms-'
check "email address" '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
check "IP address" '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b'
check "secret-shaped string" '(BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}|(api[_-]?key|password|secret)[[:space:]]*[:=][[:space:]]*[^[:space:]]{8,})'
ver=$(node -p "require('./package.json').version || ''" 2>/dev/null || echo "")
[[ "$ver" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "FAIL package.json: version '$ver' is not semver"; fail=1; }
[ "$fail" = 0 ] && echo "OK: public guard passes (version $ver)."
exit $fail
