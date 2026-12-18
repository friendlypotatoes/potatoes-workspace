---
name: overnight-queue
description: End the work day. Save the session state, then queue 1 to 3 small mechanical tasks as cards for background agents to work overnight, each with a proof command and a branch. Use when the user says "overnight", "night queue", "queue for tonight", "end the day", or wants work done while away.
---

# overnight-queue

## 1. Save state first

Rewrite `~/.agent/STATE.md` (max 30 lines: where we are, last 3 decisions, open work top 3, do not do) and the target project's own file `~/.agent/projects/<owner>/<repo>.md`, which carries the branch and sha the morning needs. Never write state to /tmp. The `handoff` skill does this.

## 2. Choose the queue (1 to 3 tasks)

Take task names from the user, or propose mechanical items from the top of the project's `TODOS.md` "Next". Each task must pass the sleeping test: the user can verify the result in under 2 minutes in the morning. Shrink or drop any task that fails it.

Never queue: design decisions, money or licensing logic, work blocked on a person, anything that touches `main`, servers or secrets, anything that deletes data.

## 3. Write one card per task

Each card carries:

- Context in one paragraph, written for a contractor who cannot ask questions.
- The finish line in one sentence.
- The proof command: it must fail when the work is wrong. Name the test file.
- The files in scope. No two cards may share a file.
- The branch: `integration/*`, or one branch per card off it.
- "Do not touch" lines.

Put the cards in one file under `~/.agent/night-queue/`, and list them in the project's file under `active:` (plus `~/.agent/STATE.md` "Open work") so the morning review knows what to expect.

## 4. Launch

Start one background agent per card (background agent tasks, herdr tabs, or headless runs). Settings for every night agent: the **Worker** row of `~/.agent/models.md` — `opencode-go/muse-ember-1.1` — passed explicitly as `model:` to the Agent tool, never left to the default and never the reviewer's seat; a cap of 40 tool calls per task, and this guardrail line in its prompt: "Work only the card. Do not push to `main`, do not touch servers, do not merge. Stop and report when the proof command passes, or after 3 failed attempts."

## 5. Report

List what launched, what was dropped and why, and which proof commands the morning must check. The morning reviews diffs and evidence before anything merges. Nothing merges without the user reading the diff.

## 6. Publish, when the morning happens on another machine

Ask one question: **will the user work on a different machine tomorrow?** If yes, unpushed work is invisible — a local branch cannot be seen from the other machine
at all, and the queue looks like it never ran. Publish before stopping, per card whose proof passes:

```sh
# the branch, so the other machine can fetch it (a branch push merges nothing)
git -C <worktree> push -u origin <branch>

# a DRAFT pull request: the diff, the proof output and the discussion live on the server,
# so the morning needs no local branch to review it
gh pr create --draft --base <base> --head <branch> --body "<card's finish line + the proof output>"

# the state and the cards
agent-state save          # stages, stamps the machine line, commits
agent-state push
```

Record in the project file's `active:` row, per branch: the sha, the proof result, and the PR number. Then say what is now readable from the
other machine, and what is not: run logs under `night-queue/out/` are gitignored and stay on this machine.

Do not publish a card whose proof fails: leave it unpushed, say so, and let the morning decide. Draft pull requests and branch pushes are safe;
merging is not, and never happens here.

If the morning happens on this machine, skip this step and say so in the report.
