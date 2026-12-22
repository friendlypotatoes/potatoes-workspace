---
name: sdlc-review
description: Independent read of an open PR against its plan — re-run every gate yourself, paste the transcript, judge correctness, safety and load, then merge or hand back. Procedure is ~/.agent/flow/review.md. Use when the user says "review this PR", "check the work", "is this proven", "re-run the gates", "can this merge", or hands over a PR whose plan says Merge is the reviewer.
---

# sdlc-review

Reads: the approved plan, its log, the PR and body, the diff · `~/.agent/flow/review.md` (instantiated
per verdict by the coordinator from files — never spawned or briefed by the foreman)
Writes: a verdict in the PR (`Role: reviewer`) and a log line. Never the code.
Then: stop. Hand the PR back, or merge if the plan grants it and every condition holds.

## Preconditions

- The **Reviewer seat** in `~/.agent/models.md` (`claude-haiku-5-5`, then `gpt-6-luna`) — the one row that is never
  a worker: it reads and refuses, it does not build.
- A PR, a plan with `Status: approved`, and a model family different from the code's — same family is a
  recompute, not a review. Say so and hand back.
- Read-only. No commit, no push, no fix, no tidy.

## Steps

1. Re-run each unit gate on the PR head. Paste the result line, not a summary.
2. Judge every AC as proven, `human`, or `not verified — reason`. Claimed is not proven.
3. Read the diff three ways — correctness, safety (data, secrets, rollback), load (10× sizes). **On a wide diff
   (>300 lines, >10 files, or a file over 1,000 lines) fan the three lenses out to read-only sub-agents** (the
   Explore row); their findings are leads you verify yourself, and you alone sign the verdict.
4. Confirm the diff stays inside the plan's file sets.
5. Ask whether the gate can fail: revert the fix in your head, or by hand. If it would still pass, refuse.
5b. Tier the verdict — `SHIP`, `SHIP with nits` (wording only: fix and merge, no new round), `NOT SHIP` (the
   gate lies, an AC is unproven or unapproved, data or a rollback is at risk, a contract broke), or `STOP`.
   From round 2 you verify round 1's findings and look for regressions, nothing else.
6. **Post it, then tell the main tab** — both pre-approved, neither is a merge:
   `gh pr review <n> --comment --body-file /tmp/review-<n>.md`, then `hc ls --json`, match
   `where = "<repo> / Main Session"`, and `hc send <addr> "REVIEW-<n>: <verdict>. Read the review comment."`
   Then `plan-check --log <plan> review verdict "<verdict>"`. A verdict that is not in the PR did not
   happen, and never wait for permission to post a comment.

## Merge

Only if the plan says `Merge: reviewer …` **and** every AC is proven or human-waived, your transcript is pasted, the
diff is in-scope, the families differ, and the gate was seen failing once. One failure: hand back with that line.
When unsure, hand back.

## Never

- Never fix, commit or push. A defect is a report.
- Never merge on the worker's word alone, and never merge unproven or unwaived ACs.
- Never review a plan instead of a PR. Plan approval is the human's act.
- Never answer only in the tab. Post the comment, then hand the tab a one-line marker.
