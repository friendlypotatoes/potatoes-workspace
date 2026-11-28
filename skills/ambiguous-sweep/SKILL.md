---
name: ambiguous-sweep
description: Sweep a codebase, a workflow, a business flow or a doc set for ambiguities — spots that admit two readings and have no proof for either — then give each one the smallest thing that would settle it. It lists the flows in scope, traces one end to end, runs one pass per kind, writes both readings for every hit, ranks the hits and names a disambiguation for each before handing the blocker to architecture-evaluation-atam, the defect to TODOS.md or ClickUp and the wording to docs-sync. Use when the user says "find the ambiguities", "sweep for ambiguity", "where is this unclear", "two of us read this differently", "audit the flows for gaps", "what is underspecified here", "which number has no owner", "does anything swallow an error", "find the silent defaults", "check the error paths", "does anyone read this status", "sweep the docs for vague requirements", or asks which parts of a flow or a doc set two careful readers could take two ways — even when they do not name this skill.
---

# ambiguous-sweep

An ambiguity is a place where two careful readers can both be right, and nobody wrote down which one holds. It
survives review because both readings look fine from where each reader stands.

The definition the whole skill hangs on: **an ambiguity is a spot that admits two readings and has no proof for
either.** Not a bug: a bug has one right reading and a wrong one. Not a missing feature. Not a style opinion. So
the output is not a list of worries: each hit ends with the smallest change that removes the second reading.

## The kinds

| Kind | Real example, one line |
|---|---|
| Missing branch | A send loop handles two failures and throws on nothing on the third, so the batch stops silently |
| Silent default | `const name = row.name ?? 'anonymous'` — nobody chose that string, and the UI now has a fake member |
| Two writers, one state | `orders.status` is set by the payment webhook and by a cron reconciler, and neither documents who wins |
| Vocabulary drift | "user" in the API means the login account, "user" in the DB means the billing entity, "member" in the UI is both |
| A status nobody reads | `in_review` exists in the model, the UI lets a human pick it, and no query ever filters on it |
| Untestable requirement | The spec says "the export should feel fast" and names no seconds and no size |
| A flow with no terminal state | An onboarding flow can sit in "awaiting verification" forever, and no job closes it |
| A retry or timeout nobody justified | `setTimeout(retry, 3000)` with max 5 tries, no comment, no owner, no reason |
| An outcome nobody declared | A batch returns 200 for "all wrote", "some wrote" and "none wrote" |

Not hits, and this keeps the sweep from becoming a nitpick generator: a comment that is merely old; a missing test
where another test already proves the behaviour; a preference between two equivalent names; a TODO whose owner and
date are known; anything one `git log` or `git blame` answers.

## Step 1. Scope and the flow inventory

List the flows by listing them, never by guessing: endpoints, cron jobs and queues, webhooks, CLI paths, ClickUp
statuses, doc flows. Write each one with its entry point and its terminal states.

Done when every flow in scope has an entry point, its terminal states, and a count of how many flows are in scope.

## Step 2. Trace one flow end to end

Pick the flow the user hits most or the one the user names. Write its path in plain sentences. Mark every branch
that stops early — `return`, `throw`, `break`, an early exit — and every state it sets on the way.

Most hits surface here, not in the searches. Do not skip this step and go straight to a grep pass.

Done when the path reads start to finish with every early stop and every written state marked.

## Step 3. The lens passes

One pass per kind. Keep searches inside the directories the trace touched.

| Lens | What counts as a hit | Where to look |
|---|---|---|
| Missing branch | An error path with no handling, a third failure, an empty result read as success | `rg -n -- 'catch\|TODO\|FIXME\|\?\?\|\|\|' <touched dirs>` |
| Silent default | A fallback value no one chose, a `catch` that swallows, `\|\|` on a required field | The same search, plus the diff of the last release |
| Two writers, one state | One column set from two services or two handlers | Read the migrations and `rg -n 'status\s*=' <dir>` |
| Vocabulary drift | One word with two meanings across layers | `rg -n -w 'user\|member\|account' <dirs>` and compare the model with the UI copy |
| A status nobody reads | A status a human sets and no code branches on, or the reverse | `rg -n '<status_name>' <dir>`, then the state model |
| Untestable requirement | A sentence with no number, no unit, no measure | Read the spec or ticket next to the flow |
| No terminal state | A state a flow can enter and no timer, job or human closes | The queue and cron inventory from Step 1 |
| Unjustified retry or timeout | A magic duration or count with no comment and no owner | `rg -n 'setTimeout\|retry\|maxAttempts\|backoff'` |
| Undeclared outcome | One response code or one return shape for several outcomes | The handler's return statements and the client's checks |

Cap: never run a sweep search repo-wide on a repo over about 5k files. Narrow the directory first and say in the
report which directories were skipped. Done when each lens has been run or explicitly marked not run, with the
reason.

## Step 4. Classify each hit

One row per hit, both readings written in full sentences. "Unclear" is not a finding.

| Field | Filled with |
|---|---|
| Kind | From the table above |
| Where | `file:line` or `doc:line` |
| Reading A | A full sentence: what a careful reader concludes, and why |
| Reading B | A full sentence: the other conclusion, and why it also fits |
| What would settle it | A test, a product answer, a doc line, a rename |
| Cost of guessing wrong | One line: what breaks, for whom |

Done when every hit has both readings and no row says "unclear".

## Step 5. Rank and disambiguate

Rank by (how likely a user hits it) times (cost of the wrong reading). For each hit give the smallest disambiguation that works, in this order of preference: a rename, one validation, one
test, one doc line, one question to a named role. A sweep that lists hits and suggests nothing is a complaint, not
work.

Done when every hit carries exactly one suggested fix and the fix is smaller than the guess it prevents.

## Step 6. Hand off

| Hit | Goes to | When |
|---|---|---|
| Blocks a design decision | `architecture-evaluation-atam` | The two readings change an interface, a schema or a boundary |
| Is plainly a defect | A `TODOS.md` item, or a ClickUp card via `clickup-work` | One reading is right and the code does the other |
| Is only wording | A docs fix via `docs-sync` | The code agrees with itself and the prose is what split |

Name the target skill in the row. Do not do the other skill's work here.

## Step 7. Report

One table: rank, kind, where, reading A in one line, reading B in one line, suggested disambiguation. Then the three
that matter most, and one recommendation for where to start.

Report in chat first. Write no file before the user says go.
