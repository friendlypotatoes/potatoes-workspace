# herdr: talking to the advisor tab

`hc` controls herdr-core, and every agent runs in a terminal that stays alive when the app window closes. So the
advisor is not a sub-agent this session spawns — it is a tab that is already open, and the reviewer talks to it with
four commands. That is the agent-to-agent protocol: the reviewer sends a brief, waits, reads the answer back, and
decides.

## Address the tab, never a number

```sh
hc ls --json      # terminals[].address, .status.app, .labels.where, .state
```

Match on `status.app` and `labels.where`, not on the address: `t5` today is `t12` after a restart, while
`my-project / 1` survives. Two tabs that both look like advisors means you ask the user which one.

Never `hc run --bg` a second advisor on your own. The tab that exists is the one the user chose, with the model they
chose.

## The four commands

| Need | Command | Notes |
|---|---|---|
| Is it alive, is it busy | `hc ls --json`, `hc get <t>` | `status.state` is `idle`, `done` or `working` |
| Send the brief | `hc send <t> "<text>"` | Pastes the text and presses enter. Long briefs: write a file, `hc put <t> <file>`, then send `read <path> and answer it` |
| Wait for it to finish | `hc wait <t> --timeout 180` | Waits until it stops working, or checks in after 180 s. `--output '<marker>'` when you need one specific line. Never `sleep`. The cap is under "Failure cases" |
| Read the answer | `hc read <t>` | Screen and history. Take the block after your marker, not the tab's earlier turns |

`hc put` prints where the file landed; use the path it prints, not the one you wrote.

## The marker

Every brief opens and closes with the same marker: `REVIEW-<n>-<subject>`, where `n` counts the rounds with this
advisor. The reviewer reads only the text between the last two markers. Without a marker, a long-lived tab answers
questions from three sessions ago and the reviewer cannot tell.

## The two messages

Both are pasted verbatim. The brief the user approved is the brief that gets sent.

**Plan brief**

```
REVIEW-1-<subject>
You are the advisor. Read-only: do not edit a file, do not write a plan.
Plan table: <pasted>
Files the units touch: <paths>
Answer four things: (1) which unit will fail and why, (2) which item is missing,
(3) which premise is wrong and what the code says instead, (4) the cheapest order.
Max 10 findings, each with one line of reason and one line of evidence (file:line or a command).
The reviewer reads this tab. Do not merge, do not push.
REVIEW-1-<subject>
```

**PR brief**

```
REVIEW-2-<pr number>
Pull request: <url>. The proof table: <pasted>
Judge three things: scope (does the diff stay in the planned files), tests (does each check fail when its code is
broken), risk (what breaks for a user after merge).
First line: SHIP or NOT SHIP. Then the findings, each with file:line and what to change.
Do not merge until the reviewer says go.
REVIEW-2-<pr number>
```

## When the advisor asks back

`hc read` shows the question. Answer it with `hc send` only if the answer is inside the brief's scope. A question
about what the user wants goes to the user, not back into the tab — the advisor is a second opinion, not a second
owner.

## Failure cases

| What you see | What to do |
|---|---|
| The tab is gone or killed | `hc ls --all`, report it, ask before starting a new one |
| `hc wait` checks in and the tab is still `working` | `hc read` to see what it is doing, then `hc wait --timeout 180` again. 3 check-ins at most (about 9 minutes in all). Then stop, report what `hc read` shows, and ask the user whether to keep waiting. No polling loop, no sleep, no silent wait |
| Rate limit or 429 text | One retry. A second time is the user's call, because it may be their paid pool |
| An answer with no verdict and no table | Ask once for the table. Prose twice is a rejected round: report it and move on |
| The answer contradicts a ratified decision | Keep it as a finding, not as an edit. The reviewer decides, and a conflict goes to the user |

## Approval

Nothing is sent to an advisor tab before the user says go, and nothing is merged on the advisor's word alone. The
sends that need a gate are: the plan brief, the PR brief, and the merge instruction. A retry of a failed send does
not need a new gate.
