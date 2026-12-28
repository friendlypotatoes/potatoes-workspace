# Phase: review

The independent read between an open PR and a merge. It runs as **implement's last step** — the implement phase
hands the PR over on its own, because a review that waits for a second command is a review that never happens —
and it runs again whenever the human invokes it directly for a re-review. The plan's `Merge:` field decides whether
the reviewer may merge; it never decides whether the review happens.

Reads: the approved plan, its log, the PR and its body, the diff, the gate commands
Writes: a verdict with a transcript, appended to the plan's log. Never the code, never the plan.
Then: stop. `Merge: human` hands back. `Merge: reviewer…` merges only if every condition below holds.
Log: `plan-check --log <plan> review <verdict> "<n> lenses, <n> re-run, <n> refused"`.

## Preconditions

- An open PR whose branch is the plan's branch, and a plan whose `Status:` is approved.
- **The Reviewer seat from `~/.agent/models.md`** — `claude-haiku-5-5` on either runner, then `gpt-6-luna`. It is the
  one row that is never a worker: haiku reads and refuses, it does not build. Say which seat ran the review.
- **Instantiated per verdict by the coordinator, never spawned or briefed by the foreman.** Pairing is an
  assignment (this reviewer owns this plan's verdicts), not shared memory: fresh context each verdict,
  seeded from files via `templates/spawn-reviewer.md` (plan, log tail, gate lines, diff). History
  between rounds comes from the log, not from carrying the last session.
- A model family different from the one that wrote the code. Same family means recompute, not verify: say so.
- The reviewer is read-only. No commit, no push, no fix. A defect is a report, never an edit.

## Steps

1. **Re-run every gate yourself.** Copy the command from the plan's unit line, run it on the PR head, paste its
   result line. A gate you did not run is not evidence, whatever the PR body says.
2. **Check each AC against what you ran**, not against the worker's sentence. Three outcomes only: proven (line
   pasted), `human` (needs the human, so it blocks unless waived), or `not verified — <why>`.
3. **Read the diff for the three lenses**:
   - **correctness** — does it do what the AC says, on the edge cases the AC names?
   - **safety** — what does it destroy or expose: data, credentials, a rollback, a user's work?
   - **load** — what breaks with real sizes: a loop over rows, an N+1, a timeout at 10× the data?

   **Fan the lenses out to sub-agents when the diff is wide** — more than ~300 changed lines, more than 10 files,
   or any file over 1,000 lines: one sub-agent per lens, each given the diff, the ACs and its single lens, each
   read-only. Use the Explore row in `models.md` for the lens agents. Under that size, read it yourself: three
   sub-agents on a 20-line diff cost more than the bug.

   The seat of the lens agents is fixed once, not chosen at the prompt:

   ```text
   pi:          Agent(prompt: "<lens> only. Diff, ACs, gate. Findings: file:line, what breaks,
                        why, which AC. Read-only.", model: "hy4-flash")
   Claude Code: Agent(subagent_type: "review-lens", prompt: "lens: safety. <diff> <ACs>")
                # ~/.claude/agents/review-lens.md sets model: haiku, effort: low, read-only tools.
                # Claude Code has no per-subagent thinking level: thinking follows the session, so
                # effort is the knob. `claude plugin validate ~/.claude/agents` checks the file.
   ```

   **A sub-agent's finding is a lead, not a fact.** You re-open the file and check each one yourself before it
   enters the verdict — a lens agent that invents a bug costs you a round and the implementer's budget. Findings
   you could not confirm are dropped and never listed. The verdict is still one seat's: **you** are the reviewer of
   record, and sub-agents never post, never log and never merge.

   Where the sub-agents work is not optional: `isolation: worktree` off (read-only), and never in the implementer's
   worktree while it is mid-edit — read the PR head in your own detached checkout, as the transcripts above do.
4. **For a UI change, check the proof at its tier before the prose** (`flow/implement.md`). First: the PR
   body must carry an **Evidence section** (PR template) naming the tier and the proof or artefact
   path — or an explicit `n/a` with a reason. No section, no verdict: refuse and name the omission.
   Functional ACs:
   HTTP black-box or Lightpanda evidence present and asserting what the AC claims — a screenshot does not
   substitute, and neither substitutes for the other. Visual ACs only: both frames present, same route, same
   viewport, difference visible at a glance — one frame, two viewports, or a screenshot of a different route
   proves nothing. Refuse the AC and say which piece is missing.
5. **Check the diff is inside the plan's file sets.** Anything else is out of scope, even if it is an improvement.
6. **Check the gate can fail, and that it runs today.** A gate that would pass with the fix reverted proves
   nothing: say so and refuse. And an AC whose proof needs the merge, the deploy, a tag, or another person is not
   unproven — it is the plan's defect: `NOT SHIP`, with "AC<n> cannot be proven at the PR head" as the finding.
   You do not waive it, you do not write "pending deploy", and you do not ask the owner to click something so the
   box goes green.
   This is the defect that costs money and the one a green tick hides best.
6b. **Tier the verdict. Only four things hold a PR:**

   | verdict | when | what happens next |
   | --- | --- | --- |
   | `SHIP` | every AC proven or waived, gates real, diff inside the file sets | merge by `Merge:` |
   | `SHIP with nits` | the code and the gates are ship; the rest is wording — a PR-body ledger line, a log entry, a doc mention, a name | the implementer fixes them in the **same** round and merges. **No new review round.** |
   | `NOT SHIP` | the gate lies or would pass reverted; an AC is unproven or was never approved; data, credentials or a rollback are at risk; the contract other code builds against is broken | hand back, fix, one more pass |
   | `STOP` | the same finding survived three rounds, or you are about to open round 4 | the human decides |

   A finding that is not one of those four is a nit, whatever its size, and a nit never buys a round. Six rounds on
   one PR, half of them paperwork, is a review that spent the implementer's budget on its own tidiness.
7. **Round 0: the cap is a gate you run first.** `~/.agent/bin/plan-check --rounds <plan>` before you read the
   diff. Exit 1 means three rounds are spent: you do not review and you do not write a verdict — you write the
   handback note and stop. Exit 0 prints which round the next one is allowed to be. Writing the verdict with
   `--log <plan> review verdict` re-counts and **exits 1 past round 2**, so an over-cap round cannot show a green
   gate in a PR body.
   Then **from round 2 on, verify — do not re-audit.** The banner tells you which round this is. Round 2 lists the round-1 findings as closed or not closed and looks for **regressions
   the fix introduced**, nothing else. A new finding that is not a regression gets a card or a follow-up plan, not
   this PR. If your own wording in the previous round caused the change, you re-read it and say SHIP — you do not
   withdraw advice into a fresh round.
8. **Post the verdict in the PR, then tell the main tab.** Both are pre-approved; neither is a merge:

   ```sh
   gh pr review <n> --comment --body-file /tmp/review-<n>.md      # the verdict block above, Role: reviewer first
   hc ls --json                                                  # find where = "<repo> / Main Session"
   hc send <that address> "REVIEW-<n>: <VERDICT line>. Read the review comment."
   plan-check --log <plan> review verdict "<n> lenses, <n> re-run, <n> refused"
   ```

   Address the tab by `where`, never by a number that outlived a restart. No `hc`: say so in the comment and
   stop — the human carries it. Writing a comment is not a merge, so never wait for permission to post one;
   waiting for permission is what leaves a review nowhere but a scrollback.

## Verdict

If the repo has `.github/REVIEW_TEMPLATE.md` (license-manager does), **that file owns the format** — fill it, do not
invent a second shape. The block below is the fallback for repos without one.

```
Role: reviewer

Re-run: <command> -> <result line>
AC1 proven · AC2 proven · AC3 human (waived, reason) · AC4 not verified (needs Docker)
Lenses: correctness ok · safety ok · load ok
Out of scope: none | <file> — <why>
Gate can fail: yes (reverted <x> by hand, went red) | not checked

VERDICT: merge | hand back — <the one reason>
```

## Hand back

A hand-back is not a freeze. It goes to whoever wrote the code, with the line that failed; they fix, re-run
**every** gate, push, and ask for one more pass. Three rounds, then the human decides:
a review loop that never converges is a design problem, not a fourth round.

That cap is now countable rather than remembered: `plan-check --log <plan> review verdict "..."` prints which
round this review is, and **exits 1 past three**. The count comes from the log, so a seat that never logs a round
is not protected by the cap: `--rounds` saying "0 logged" on a PR that has already been reviewed once means the
earlier rounds are invisible, and that is a defect to report, not a licence to review. **A round 4 needs the human's word** — the implementer's automatic
hand-off covers round 1 only. Six rounds in 28 minutes on 2026-12-08 — three of them for a PR-body line — is the
run the tiers above exist to prevent.

A finding that contradicts an AC is not polish. If finding says the AC's own proof can pass while the bug is
present, the AC is not proven and the finding must be fixed, or recorded as a `shortcut:` line with its condition —
never waived by silence.

## Merge, when the plan says `Merge: reviewer …`

On probation: `plan-check` warns while a plan grants it, and plans stay `human` until five transcripts have
caught something the human missed. Until then this section is a procedure nobody should exercise.

Merge only if **all** hold: every AC is proven or explicitly waived, the transcript is pasted, the diff is inside
the file sets, the families differ, the gate was seen failing once. Any single failure hands the PR back with the
line that failed. When unsure, hand back: a wrong merge costs more than a late one.

## Never

- Do not fix, commit, force-push, or tidy anything. Read-only.
- Do not merge a plan whose ACs are `human` or `not verified` without a waiver written by the human.
- Do not tell the implementer to stop. Hand back with the failing line and let the loop run.
- Do not accept "the worker said the gate passed" as a re-run.
- Do not review in the tab only. A verdict that is not in the PR did not happen.
- Do not review a plan before its PR exists. Intent is the human's approval, not yours.
