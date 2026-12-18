---
name: sdlc-maintain
description: Close out shipped work — audit every acceptance criterion, file what was learned into its one owning document, move the plan to done, regenerate the index. Procedure is ~/.agent/flow/maintain.md. Use when the user says "close this out", "what did we learn", "is this actually done", or after a merge at the end of a week.
---

# sdlc-maintain

Reads: the merged PR and its body · the plan artifact · `~/.agent/STATE.md` · the project's `TODOS.md` and `docs/`
Writes: one docs delta · the plan moved to `docs/plans/done/` with the shipped sha · a regenerated `INDEX.md` · a
record line.
Then: stop. Say "next: sdlc-plan, when there is something new".

## Preconditions

- A merged PR or a closed card, and the plan it came from. No plan means the work shipped without a record: say
  that plainly and write the gap down first.
- The PR body's AC checklist — that is the input to step 1.

## Steps

1. **AC audit.** Each AC is proven (a gate line re-run, or a dated `human` observation) or filed as a known gap.
2. **File what was learned.** One owner per item: `TODOS.md`, an ADR, a runbook line, a glossary term. Use
   `verdict-triage` when the input is a report or a review.
3. **Sync the docs** with `docs-sync`: one fact, one home, with a citation.
4. **Move the plan** to `docs/plans/done/`, writing the shipped sha on it.
5. **Regenerate the index**: `~/.agent/bin/plan-check --index docs/plans` (active rows in `INDEX.md`, done rows
   in `ARCHIVE.md`).

## Retention — the plan is a work order, git is the archive

- Active plans (`docs/plans/*.md`) target ≤3. More than that is a finding: name the stale draft and either
  approve, supersede, or delete it. An abandoned draft is deleted, never archived — git history remembers it.
- A done plan pair may leave HEAD after a cooling period (default one quarter) once its `ARCHIVE.md` row
  carries slug, date and shipped sha: the full text stays reachable at `git show <sha>:<path>`. If an audit
  needs it in-tree, move it to `docs/plans/archive/<yyyy>/` instead of deleting.
- `-v2` is only for intent or scope changes. Corrections to an approved plan go in its log, not a new file.
6. **Record it**: PR body or card comment — what shipped, the gate lines, and one `filed: <item> -> <path>` line
   per thing moved in steps 2–3.

## Exit gate

No fact in two files. No decision only in chat. **Every citation opens** — each reference names a file that
holds the claim. That third clause catches an invented citation, which this repo has shipped once already.

## Never

- Never rewrite the plan; divergence is a `-v2` or a `TODOS` entry.
- Never restate a repo's own documentation here.
- Never open a second copy of an already-answered question.
