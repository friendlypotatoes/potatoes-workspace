---
name: clickup-work
description: Work through the user's ClickUp cards (bugs, requests, tasks, stories) for a project, from plan to fix to QA hand-off. By default it takes every card assigned to the user in "to do" (all card types, never "backlog"), plans the fix for each; for every card in "progress" it checks the work end to end and moves the ones the evidence proves done to "in qa"; and it re-checks every card in "in qa" to confirm it is really solved. Use when the user says "check the clickup", "do the cards", "check the bugs", "what's on clickup", "the cards in progress", names card ids like PROJECT-30401, or asks whether the cards in QA are done.
---

# clickup-work

Turn the user's ClickUp cards into verified fixes. Plan first, wait for "go", then fix, then report each card with
evidence.

## Step 1. Find the cards

If the user names card ids, use only those. Otherwise use the defaults:

| Filter | Default |
|---|---|
| Project | The folder the user names. If none, ask once, then use the "Known projects" row |
| Card types | All lists in the folder (Bug, Request, Task, Story). Not only bugs |
| Status | `to do` → work on it. `progress` → check it end to end (Step 3). `in qa` → verify it (Step 4). Never touch `backlog` |
| Assignee | The user (`me`). Other people's cards only if the user asks for "all" |

Use `clickup_filter_tasks` with `folder_ids`, `statuses: ["to do", "progress", "in qa"]`, `assignees: ["me"]`. Page until
`has_more` is false. For each card, `clickup_get_task` with `include: ["description", "attachments", "subtasks"]` and
read `clickup_get_task_comments`. The newest comment can change what the card asks: follow the latest instruction.

Download every attachment that defines the result (an Excel template, a screenshot, a design) and read it fully
before planning. A template is the spec: match its layout, sheet names and wording exactly.

## Step 2. Plan (to do cards)

Show one table and stop:

| Card | Type | What it asks (plain words) | Cause (if a bug) | Fix | Repos | Size |
|---|---|---|---|---|---|---|

- Find the cause in the code and the data before you write the plan. Cite `file:line`. Say "not found yet" if so.
- A request card split into FE / BE / Integration cards is one piece of work: plan it once, list all its card ids.
- If a card is unclear, write the exact question in the table. Do not guess the behaviour.

Wait for "go". The user may pick a subset.

## Step 3. Checks (in progress cards)

A card in `progress` says only that someone touched it: it may be barely started, half done, or finished and never
moved. Decide which, from evidence, before you plan anything for it.

1. Find the work: `git log --all --oneline -i --grep=<card id>` in each repo of the project, read the diffs, and list
   the branches that contain them: `git branch -r --contains <sha>`.
2. Read the card's "Expected Result" and the newest comment. Write the result as a numbered list of points.
3. Walk that list against the code and the running system: call the API, query the data, open the page. A diff that
   touches the right file is not the result.
4. Give the card one state:

| State | Meaning | Next |
|---|---|---|
| Not started | No commit, no half-change | Plan it as a `to do` card (Step 2) |
| Halfway | Part of the result exists, part does not | Plan only the part that is missing, and name the part already there |
| Done | Every point of the expected result holds, with evidence | Offer to move it to `in qa` |
| Stale | The card no longer matches the code: renamed, or solved elsewhere | Name what it collides with, ask before moving |

Never move a card on your own. Report the state with the evidence, and offer the move.

## Step 4. Verify (in qa cards)

For each card in "in qa", decide if it is really solved. Do not trust the status.

1. Find the change: `git log --all --oneline -i --grep=<card id>` in each repo of the project, then read the diff.
2. Check the change is on the deploy branch (`git branch -r --contains <sha>`).
3. Check the behaviour against the card's "Expected Result", with real data where you can: call the API, query the
   database, export the file and count. For UI cards, fetch the route and assert on the response (HTTP
   black-box); if the claim needs JS-rendered behaviour, use headless Lightpanda (`lightpanda fetch --dump markdown`). Take a
   screenshot (`browse`, the human's browser) only when the Expected Result is itself visual. A
   card that Step 3 already proved done arrives here with its evidence: re-check it, do not trust it.
4. Give one verdict per card:

| Verdict | Meaning |
|---|---|
| Solved | Evidence shows the expected result. Name the evidence |
| Not solved | Evidence shows a gap. Say what still differs. It goes back into Step 2's plan |
| Not deployed | Fixed in code, but not on the deploy branch or the server yet |
| Can't verify | Say exactly what is missing (access, data, a browser) |

Never move a card. Report the verdicts with the plan.

## Step 5. Fix

After "go": fix in each repo, on the project's working branch. Run that repo's lint/build/tests for what you
changed. Put the card id in each commit message. Commit and push only when the user's current message asks for it.

## Step 6. Report and hand off

```
| Card | Verdict / result | Evidence | Commit |
```

Then offer, and do only after the user says yes:
- Move fixed cards to `in qa`.
- Post a comment on each card: cause, fix, how to check. Write it in the card's language (Indonesian cards get an
  Indonesian comment). Plain words, no code jargon.

## Known projects

This file is public, so the real project map (client names, folder ids, repo paths) stays in your agent's private
memory, not here. One row looks like this:

| Project | ClickUp folder | Repos | Branch |
|---|---|---|---|
| `<project>` | `<folder name>` (id `<folder id>`): lists Bug, Request, Story | `<repo>`, `<repo>` | `<working branch>` |

Statuses in the example project: backlog → to do → progress → in qa → ready to deploy → Closed.
