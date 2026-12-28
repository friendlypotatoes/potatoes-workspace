<!--
One scope per pull request. Fill every section; write "n/a" with a reason, never leave one empty.
Roles, not names. No emails, handles, client names or other personal identifiers (CLAUDE.md, rule 6).
-->

## What

<!-- One or two sentences: what changes. -->

## Why

<!-- The failure or finding this answers (docs/FINDINGS.md, an ADR, a real session). Keep every hedge at its strength. -->

## Who

<!-- Roles only. Who decides, who reviews, who is affected. An agent never verifies its own work. -->

- Decides:
- Reviews:
- Affected:

## Where

<!-- The folders and workflows this touches, and what it deliberately does not touch. -->

## When

<!-- Merge order and dependencies. Stacked on #<n>? Blocks #<n>? Anything that must land first? -->

## How

<!-- The approach in a few lines, and the alternative you did not take. -->

## Files changed

| File | Change | Why |
|---|---|---|
| `path/to/file` | added / changed / removed | one line |

## Evidence

<!-- Tiered proof (flow/implement.md): tier 1 HTTP black-box, tier 2 Lightpanda text,
tier 3 screenshot pair for visual claims only. Paste commands + output, attach screenshots,
or name the artefact path + route + viewport. Local paths alone prove nothing to a reader
without the files. No UI/functional claim: write "n/a — <reason>". -->

- Tier:
- Proof:
- Artefacts (attached or named path/route/viewport, or n/a):

## Done gate

<!-- docs/FINDINGS.md, workflow 2. Paste each command and its result line. -->

1. Proof (must fail when the work is broken):
   ```
   <command>
   <result line>
   ```
2. No regression:
   ```
   npm run check
   <result line>
   ```
3. Not run, and why:

## Risks and open questions

<!-- What could break for a user after merge, and what is still undecided. -->

## Checklist

- [ ] One scope; unrelated problems are listed above, not fixed here.
- [ ] Evidence section filled (tier + proof/artefact, or n/a with a reason).
- [ ] No personal identifier, client name, internal repo name or secret in the diff or this text.
- [ ] `CHANGELOG.md` updated if something versioned changed.
- [ ] Nothing pushed to `main`; merge is by a human who read the diff.
