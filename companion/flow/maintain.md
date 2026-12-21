# Phase: maintain

The close. Two triggers: right after a ship, and at the start of a week. Not continuous.

Reads: the merged PR and its body, the plan artifact, `~/.agent/STATE.md`, the project's `TODOS.md` and `docs/`
Writes: one docs delta, the plan moved to `docs/plans/done/`, a regenerated `INDEX.md`, a record line
Then: stop. Say "next: sdlc-plan, when there is something new".
Log: after every state change, append one line with
`~/.agent/bin/plan-check --log <plan> <phase> <event> [note]`. It writes `<plan>.log.md` beside the plan;
the plan itself is never edited, and `--index` shows the last event.

## Preconditions

- A merged PR or a closed card, and the plan it came from. No plan means the work shipped without a record:
  say that plainly and write the gap down before anything else.
- The PR body's AC checklist, which is the input to step 1.

## Steps

1. **AC audit.** Every AC is either proven in the record, or filed as a known gap. "Proven" means a gate line
   re-run, or a `human` observation with a date and a name.
2. **File what was learned.** A bug found, a decision changed, a surprise: each goes to its one owner — a
   `TODOS.md` entry, an ADR, a runbook line, a glossary term. Use `verdict-triage` when the input is a report
   or a review.
3. **Sync the docs.** `docs-sync`: one fact, one home, with a citation. Nothing copied into a second file.
4. **Move the plan, and flip it.** `Status: done` and `Sha: <merge sha>` in the header, then
   `git mv docs/plans/<plan>.md docs/plans/done/` with its `.log.md` and any `.deploy.md`. Without the flip the
   archive lies, and `plan-check` errors on both halves of that mismatch. **`done/` is not an archive, it is a
   queue for the collapse:** once it holds more than 30 files, each plan becomes one row in
   `done/README.md` — `date | slug | sha | one line of what shipped` — and the plan, log and deploy files are
   `git rm`'d. Git keeps the full text at that sha (`git show <sha>:docs/plans/<name>.md`), so the folder
   stops growing and nothing is lost. A row with no sha is not collapsible.
5. **Regenerate the index.** `~/.agent/bin/plan-check --index docs/plans`.
6. **Record it.** PR body or card comment: what shipped, the gate lines, and the `filed:` lines — one per thing
   moved in step 2 or 3.

## Growth

Three folders grow without anyone deciding to grow them, and each has one rule and one check
(`~/.agent/bin/docs-budget`):

| surface | rule |
|---|---|
| `~/.agent/{night-queue,out,briefs}` | scratch, not a record. Gone after 7 days. Nothing there is citable. |
| `docs/plans/` | 2 files per live plan, and a shipped plan collapses to one row (step 4). |
| `docs/**` single file | a doc past 800 lines is two docs. Split it, do not append. |

`flow/*.md` has a total budget of 600 lines (now 509). A new rule that needs room deletes a rule that has
one: one rule, one owner. The check is mechanical and costs no tokens, so it can run anywhere.

## Exit gate

No fact in two files. No decision only in chat. **Every citation opens**: each reference names a file that
exists and holds the claim. That third clause is the one that catches an invented citation, which is a real
defect this repo has already shipped once.

## Output artifact

The docs delta (a small PR, or a commit on the same branch when the change is trivial), the moved plan, the
regenerated index.

## Never

- Do not rewrite the plan. If reality diverged, that is a `-v2` or a `TODOS` entry, not an edit.
- Do not restate a repo's own documentation here.
- Do not open a second copy of an already-answered question.
