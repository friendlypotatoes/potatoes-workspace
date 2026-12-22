# Phase: implement

Runs an approved plan as waves of workers. The dispatch contract lives here, not in the global rules and not in a
skill.

Reads: `docs/plans/<slug>.md` (approved), `~/.agent/models.md`, `~/.agent/templates/worker-brief.md`,
`~/.pi/agent/AGENTS.md`
Writes: a branch and a PR. Never the plan.
Then: stop. Do not deploy, do not close out. Say "next: sdlc-deploy or sdlc-maintain, if you want it".
Log: after every state change, append one line with
`~/.agent/bin/plan-check --log <plan> <phase> <event> [note]`. It writes `<plan>.log.md` beside the plan;
the plan itself is never edited, and `--index` shows the last event.

## Preconditions

- An approved plan: `plan-check <file>` PASS. No plan, no dispatch. This is the whole gate.
- Units are disjoint and each has a gate that has been seen red. `plan-check` enforces the first; only you
  can check the second by reading the plan.

## Steps

0. **Route each unit by its kind, before sizing anything.** `whats-next` tags each row `code`, `deploy`, `decision`,
   `message` or `custody` (`skills/whats-next/SKILL.md` step 7). Only `code` becomes a unit with a worker:

   | Kind | Treatment here |
   | --- | --- |
   | `code` | a unit, a worker, a gate line — the rest of this file |
   | `housekeeping` | a unit too, in the **same plan**: branch and worktree litter, a stale `STATE.md`, a doc that lies. Usually the session does it, its gate is a count that goes to zero (`git worktree list \| grep -c worktree` → 1), and it carries a log line like any other. Never a side channel: work done off the plan is work nobody approved and nothing proves |
   | `deploy` | not a unit: `flow/deploy.md` and a `<plan>.deploy.md`, human hands. Stop and say so |
   | `decision` | not a unit: the human's word, or one advisor call (`flow/plan.md` step 8), recorded in the log |
   | `message` | not a unit: written in the session, read by the human before it is sent |
   | `custody` | not a unit: a named person signs. An agent that "prepares" it has done nothing |

   A plan that arrives with a deploy act as a unit is a plan defect: send it back rather than dispatch a worker at
   something no diff can close.

1. **Size the job by its shape** (how much can run in parallel). The plan already carries its `Type:`, which decides the evidence; the shape decides the worker count.

   | Shape | When | Workers |
   | --- | --- | --- |
   | port | moves code between branches: cherry-pick, adapt, mechanical | 3-4 |
   | shallow-fix | a local bug in a small module; the fix reads no flow | 1-2 |
   | surgery | a fix inside a big shared component whose behaviour lives in scattered state (wizard or form state, write order, keys): any target file over 2,000 lines, or a fix needing a flow trace to explain | 3-5, minimum 3 |
   | tests | behaviour known, coverage missing | 1-2, its own brief(s), parallel with the fixes |
   | merge | conflicts, unions, restacks | main session only |
   | audit | re-run proofs, verify claims | reviewer seat only |

   Worker floor and ceiling: 1 for 2 files under 1,000 lines each; 2 for 3-5 files, one file of 1,000-3,000
   lines, or fixes bundled with their tests — sized by how much code moves. A port is 3-4: its slices are
   independent cherry-picks, so they run in parallel, and the adapt work gets a second reader.

   **Surgery starts at 3 and never drops below it**: a fix whose behaviour lives in scattered state needs a
   second reader and a third pair of hands on the flow trace, so 3 to 5 by how much shared state the trace crosses.
   The ceiling stays 5 for everything: 6 or more files, one file over 3,000 lines, or a wave of 3 or more branches.

2. **Group into waves of 3-5 units.** Never two units in one file in one wave. More than 5 units is two
   waves; the grouping is the dispatcher's call and is not written into the plan.
3. **Brief each unit self-contained.** Identity, `Role: worker (<plan> u2)`, the goal, the exact files,
   the gate command and its expected line, the rules that matter pasted in. A worker reads no rule file.
   Scope the brief to the narrowest target: file and line numbers when known, else the file list, else
   the folder; never "the app" or "the feature".
4. **Open the PR ready for review at the first unit.** Its body is the progress ledger: plan path, and the AC
   list with one box each, each with `covered` / `not covered`. Not a draft — the human and the reviewer both
   watch the ready queue, and a draft hides the work from it. The consequence, stated once: with no branch
   protection and no branch rules on a private repo, nothing mechanical stops a merge now, so the ledger in the
   body is the only barrier. Keep the PR unmerged until every AC is proven.
5. **Run the wave. You dispatch, you do not implement.** Each worker: one unit, one diff, one gate line, one
   commit. The main session's own edit is a defect in this step, not diligence: it pays for every diff it reads
   at 350k of context, and that is the cost lever, not the token price. It writes the plan, hands out units,
   reads **gate lines**, and decides. When a line fails, the worker that owns the unit gets it back — the
   dispatcher does not reach into the file. Two exceptions, both logged in the plan's log: one line `Dispatched
   by hand: <why>` when the harness is down, and the merge, which is the human's.
6. **Who runs what — each check once, by one seat.** Worker: its narrow gate, plus one whole-diff revert
   (gate must fail without its diff). Verifier (`hy4-flash`): the full suite + ready, **once**, on the wave's
   tree, lines verbatim — it proves, never fixes. Reviewer: narrow re-runs + per-finding mutation probes
   (`flow/review.md` step 6) and the three lenses, transcript pasted. Nobody repeats another seat's run, and
   your own eyes are not a seat either.
7. **Loop once per unit — resume before relaunch.** A failing gate line goes back **verbatim**, max 3 rounds.
   A stopped/interrupted worker is resumed (`Agent(resume: <id>)`, brief = failing line + where it stopped); a
   fresh twin re-reads ~50k tokens to fix one test. Fresh spawn only if resume fails or the unit is re-scoped —
   log which. Then the unit goes to the human with the failing line.
8. **Hand the PR to the reviewer, then stop.** This is the one handoff the phase makes on its own, because
   review is read-only and worthless if it waits — and it covers **round 1 only**. Before handing over, run
   `plan-check --log <plan> review verdict "handoff"`; if it answers "ROUND 4 refused" or exits 1, do not send:
   the PR goes to the human with the two verdicts attached. Fill `templates/reviewer-brief.md`, write it to
   `/tmp/review-<n>.md`, then

   ```sh
   hc ls --json                                  # match where = "<repo> / Reviewer"
   hc put <tab> /tmp/review-<n>.md
   hc send <tab> "REVIEW-<n>: read /tmp/review-<n>.md and work it. Post your verdict on PR #<n>."
   ```

   The brief **points at `flow/review.md` and never restates it**: a reviewer that gets its procedure in a message
   accepts an older procedure, and the round cap it was given stops existing. No reviewer tab: say so, leave the
   brief at that path, and stop — never `hc run --bg` a new reviewer.
   Then mark the PR ready if every AC is proven, and end the phase.
9. **Merge serially, one at a time.** Merging is the human's word except on a scratch branch behind a
   green gate. The reviewer may merge only if the plan grants it (`Merge: reviewer`, on probation).

## State, after every unit that lands

A unit is not done when its worker says so; it is done when three lines exist. After each green gate, before the
next dispatch:

1. `plan-check --log <plan> implement done u<n> "<the gate line>"` — no log line, indistinguishable from never ran;
2. `~/.agent/STATE.md` — **Where we are** / **Last 3 decisions** in place, 30 lines max. Stale state redoes work;
3. the PR body's AC box, ticked with `covered:` / `not covered:`.

## After the reviewer's verdict

A verdict is a **second dispatch, not a conversation.** `NOT SHIP` comes back as a fix list, and each finding
enters the same machinery as a unit: files, a gate that proves *it* closed (and would fail if the fix were
reverted), a worker brief with the finding quoted verbatim, `Role: worker (<plan> fix2)`. Findings that share a
file set share one worker; findings that share nothing run in parallel. **Cap a fix bundle at ~3 findings or one
file cluster per worker** — more findings means more parallel fix workers, not a bigger brief. Log it once:
`plan-check --log <plan> implement fix "<finding ids>"`.

**The main session does not fix findings itself.** That is the same defect as step 5 with a reviewer's name on
it: it pays 350k of context to save one dispatch, and the fix arrives with no gate line and no worker who can be
told it failed. The one exception is a nit from `SHIP with nits` — wording in a PR body, a log line, a doc
mention — because a dispatch costs more than the edit; those get fixed inline, in the same round, and no new
review round is opened for them. Then re-run review **only** if the round cap allows (`plan-check --rounds`).

## Exit gate

Every unit's gate line is in the PR body and was re-run by the **Verifier** seat or the reviewer; every AC is
proven or listed as waived; the diff is limited to the plan's file sets; every reviewer finding is closed by a
gate line or listed as deferred with its own card.

## Output artifact

A PR against the plan's base branch. It never edits the plan; if reality diverged, the plan gets a `-v2`.

## The AC ledger

Every tick in the PR body carries what the gate exercised and what it did not:

```
- [x] AC2 ends red when the tests did not execute | covered: forced hook timeout on a scratch commit
                                                  | not covered: a filtered run, an excluded file
```

`not covered` is what a reviewer reads first. A tick without it is a claim, and a claim is what AC2 of
`ci-local-gate` was: proven in one direction, failing open in another.

**A UI change proves itself at the cheapest tier that can falsify it, not with a sentence.** A browser is the
last resort, not the first: Chromium is heavy to run and every screenshot an agent loads costs image tokens on
all of it. Three tiers, in order — use the first one whose evidence would go red if the AC were false:

1. **HTTP black-box (default).** Fetch the route and assert on the response — status, and the content the AC
   claims is present (or absent). Text in, text out, no browser at all:

   ```sh
   curl -s -o /dev/null -w '%{http_code}' <url>        # 200, or the AC's expected status
   curl -s <url> | grep -F '<text the AC claims>'      # present; invert for must-not-appear claims
   ```

2. **Rendered functionality: Lightpanda.** If the claim is about what the page *does* once JavaScript runs
   (rendered list, empty state swapped in, computed content), fetch it with headless Lightpanda instead of
   Chromium. It renders in-page JS and returns markdown/text — the behaviour, without images or a full browser:

   ```sh
   lightpanda fetch --dump markdown <url> | grep -F '<rendered text the AC claims>'
   ```

   (This session's `web_fetch` tool is the same engine.) Tier 2 proves function; it proves nothing about
   appearance.

3. **Visual ACs only: a screenshot pair.** When the claim *is* appearance — layout, spacing, a state styled
   differently — tiers 1–2 cannot falsify it, so take the before/after pair as before. One pair per changed
   view, same route at the same viewport, route plus viewport written next to it:

   ```
   - [x] AC3 the empty state says what to do next | proof: screenshots (tier 3 — visual claim)
         before: ~/.agent/out/shots/empty-state/before.png (/licenses, 1280x800) · after: …/after.png (same)
         diff: ~/.agent/out/shots/empty-state/diff.png — 41x1 region, not blank
         covered: default, empty, and one row added · not covered: mobile (375x812), RTL
   ```

Three rules, because every tier lies easily:

1. **Name the route, the tier and the expectation.** An unlabelled result cannot be reproduced: HTTP status or
   grep text (tiers 1–2), or route and viewport (tier 3). The ledger line carries the command and what it returned.
2. **Tier-3 artefacts are named in the PR body, and live outside the repo.** Saved under
   `~/.agent/out/shots/<slug>/` and listed in the ledger with path, route and viewport — screenshots are not
   committed, they are attached by the human when they want them visible. A `/tmp` path is not evidence; a named
   path plus the diff result is.
3. **No proof at the tier the AC needs, no tick.** A tier-1/2 pass does not tick a visual AC, and a screenshot
   does not substitute for a functional assertion. If the tier the AC needs cannot be run, the AC stays
   `not verified — needs a human screenshot run, <route>` (tier 3) and blocks merge unless the human waives it.
   Asking for the pair is the correct outcome; ticking it on a description is not.

   On this machine `browse` drives the human's own Brave, so a tier-3 AC is provable by an agent without a login
   script. One tab, one viewport, one route, smallest viewport that shows the claim:

   ```sh
   browse navigate <url>                                  # prints the tab id
   browse emulate --tab <id> --viewport '{"width":1280,"height":800}'   # both frames, same width
   browse screenshot --tab <id> --path before.png
   # apply the change, reload, then:
   browse screenshot --tab <id> --path after.png
   browse screenshot_diff --tab <id> --baseline before.png
   ```

   Keep both PNGs under `~/.agent/out/shots/<slug>/`, name their paths in the AC line, and hand them to the human
   to drag into the PR if they want them visible. `screenshot_diff` is the check the AC claims: a blank rectangle
   means the pair shows no change and the AC is unproven. Different widths, different routes or a different browser profile are not a
   pair — the same rule as above, and the reason both frames name their route and viewport.

## Foreman pool — parallel plans, thin coordinator

One **foreman** runs one approved plan end to end; a **reviewer** is co-assigned to the same plan
(pairing is an assignment, not shared memory — see `flow/review.md`). The advisor writes plans and
spawns nobody; the coordinator (the human, a thin main session, or `scripts/pool.sh`) spawns both.

- **Sizing.** `pairs = min(approved plans whose file sets are disjoint from running plans, CAP)`
  with `CAP` default 2 per repo (`POOL_CAP`). XS/S plans get no pair — the session executes inline.
  M/L plans get one pair; width inside the plan still follows the wave rules above.
- **Disjointness is across plans too.** Two active plans touching one file never run together; the
  later one queues with the overlap named. `pool.sh --dry-run` prints `SPAWN` / `BLOCKED` / `QUEUED`.
- **Lifecycle.** A foreman session lasts one wave: fresh headless spawn (`pi -p` / `claude -p`, or
  Agent with `inherit_context: false`), seeded only by `templates/spawn-foreman.md` + the plan path;
  it loads the hot tier (STATE probes, plan, log tail) itself. Continuity lives in the plan log,
  never in a long-lived session. The foreman writes **only its plan's log** — global `STATE.md`
  belongs to the coordinator.
- **Spawn authority.** Foreman spawns workers and the verifier. It never spawns or briefs the
  reviewer; the coordinator instantiates the reviewer per verdict from files (see `flow/review.md`).
- **Daemon form (optional).** `scripts/coordinator.sh` holds the coordinator role continuously:
  watches the plans dir, spawns pairs to cap, reaps finished foremen, warns on stale logs.
  Visibility: `coordinator.sh status|tail <plan>|stop` (state under `~/.local/state/potatoes-pool`).
  Run it somewhere you can see it — the foreman log is the window into a headless run.

## Merge

The plan decides who merges, in its `Merge:` field. The procedure is `flow/review.md`: the reviewer re-runs every
gate itself, pastes the transcript, and merges only if the plan grants it and no AC is `human` or `not verified`
without a waiver. `Merge: human` (the default) fills the AC checklist and hands the PR back.
`Merge: reviewer` is **on probation**: keep plans at `human` until a reviewer's transcripts have caught something
the human missed five plans running. `plan-check` warns while it is granted.

## Never

- Never merge to `main`/`develop` or `staging` (if staging exist in the repo) in an office repo, push to a production node, or apply data.
- Never dispatch a unit whose file set overlaps another unit in the same wave.
- Never accept a worker's summary as evidence; re-run the gate.
- Never widen scope in a unit because the code "obviously needed it".
