#!/usr/bin/env bash
# Structural check for the skill library: every skills/<name>/ must have a SKILL.md
# with a name and a description in its frontmatter, and the name must match the folder.
# skills/README.md must list every folder and link only folders that exist.
set -euo pipefail
cd "$(dirname "$0")/.."
fail=0
for d in skills/*/; do
  name=$(basename "$d")
  f="$d/SKILL.md"
  if [ ! -f "$f" ]; then echo "FAIL $name: no SKILL.md"; fail=1; continue; fi
  head -5 "$f" | grep -q '^name: ' || { echo "FAIL $name: SKILL.md has no name in frontmatter"; fail=1; }
  head -8 "$f" | grep -q '^description: ' || { echo "FAIL $name: SKILL.md has no description in frontmatter"; fail=1; }
  declared=$(head -5 "$f" | sed -n 's/^name:[[:space:]]*"\{0,1\}\([^"]*\)"\{0,1\}[[:space:]]*$/\1/p' | head -1)
  [ "$declared" = "$name" ] || { echo "FAIL $name: name does not match the folder (declared: $declared)"; fail=1; }
done
# the README index must list every skill folder, and link only folders that exist
for d in skills/*/; do
  name=$(basename "$d")
  grep -q "](${name}/SKILL.md)" skills/README.md || { echo "FAIL $name: not listed in skills/README.md"; fail=1; }
done
for linked in $(grep -o '](\([a-z0-9-]*\)/SKILL.md)' skills/README.md | sed 's/^](\(.*\)\/SKILL.md)$/\1/'); do
  [ -d "skills/$linked" ] || { echo "FAIL skills/README.md lists $linked, but skills/$linked/ does not exist"; fail=1; }
done
# brand guard: this library stays general — no company or product name under skills/
for hit in $(grep -rliE 'ohara|molca|savior|inafood|pqm|pkt|lnd-|lms-' skills/); do
  m=$(grep -ioE 'ohara|molca|savior|inafood|pqm|pkt|lnd-|lms-' "$hit" | head -1 | tr '[:upper:]' '[:lower:]')
  echo "FAIL $hit: names a brand ($m)"; fail=1
done
# description guard: a description over 1024 characters stops the skill loading, silently
for f in skills/*/SKILL.md; do
  len=$(grep -m1 '^description:' "$f" | awk '{ print length($0) - 13 }')
  [ "${len:-0}" -gt 1024 ] && { echo "FAIL $f: description is ${len} characters, over the 1024 limit (the skill will not load)"; fail=1; }
done
# yaml guard: an unquoted ": " inside the description makes the frontmatter unparseable, so the skill never loads
for f in skills/*/SKILL.md; do
  n=$(grep -m1 '^description:' "$f" | grep -o ': ' | wc -l | tr -d ' ')
  [ "${n:-0}" -gt 1 ] && { echo "FAIL $f: description contains an unquoted ': ' — the frontmatter will not parse and the skill never loads"; fail=1; }
done
# trigger guard: no quoted trigger phrase may be claimed by two skills (routing ambiguity)
declare -A seen_phrase=()
for f in skills/*/SKILL.md; do
  name=$(basename "$(dirname "$f")")
  while IFS= read -r raw; do
    phrase=${raw//\"/}
    [ -z "$phrase" ] && continue
    if [ -n "${seen_phrase[$phrase]:-}" ] && [ "${seen_phrase[$phrase]}" != "$name" ]; then
      echo "FAIL $f: trigger phrase \"$phrase\" also claimed by ${seen_phrase[$phrase]} (see evals/triggers.md)"; fail=1
    else
      seen_phrase[$phrase]="$name"
    fi
  done < <(grep -m1 '^description:' "$f" | grep -o '"[^"]*"' | sort -u)
done
[ "$fail" = 0 ] && echo "OK: $(ls -d skills/*/ | wc -l) skill(s) pass."
exit $fail
