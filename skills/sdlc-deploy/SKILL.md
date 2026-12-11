---
name: sdlc-deploy
description: Prepare and verify a deploy of shipped code — the window, the pinned dump, the rollback name, the image actually live, the cold-start restore, the business number. The agent writes the artifact and verifies read-only; the human runs every command. Procedure is ~/.agent/flow/deploy.md. Use when the user says "deploy this", "ship it", "apply it", "cut a release", "push it to staging", or asks whether a deployed change is actually live.
---

# sdlc-deploy

Reads: `~/.agent/templates/deploy.md` · the merged commit and image digest · the plan artifact · the project's runbook `docs/runbooks/<action>.md` ·
`~/.agent/STATE.md`
Writes: `docs/plans/<slug>.deploy.md` — steps as units, each with an observable gate — then records the human's
outputs against it.
Then: stop. Do not close out. Say "next: sdlc-maintain, if you want it".

## Preconditions — all four, as facts

1. A **window** where someone watches for an hour. Not during a cron run.
2. A **pinned dump** when data changes: path, size, sha256. If it cannot be restored, there is no deploy.
3. A **named rollback**: the previous tag or digest, and the command that restores it.
4. **Human hands.** `ssh` and production access are not an agent's, ever. You write, predict, and verify.

## The seven gates

```
d1  which system am I on        curl $BASE/health -> build id + env name match the intent
d2  dump pinned                 path + size + sha256; pg_restore --list -> N objects
d3  image actually live         container digest == merged commit's image, started AFTER the merge
d4  data dry-run                row counts per table, 0 writes
d5  apply                       row counts equal the dry-run
d6  cold-start restore from d2  boots, counts equal       <- the rehearsal, not a separate test
d7  the business number         <query> -> the expected total
```

`d1` because a mock URL looks like a real one until you print it. `d3` because "container running" is not "code
live", and a deploy that reports success on yesterday's image is the most common silent failure.

## Never

- Never apply without the pin, and never treat a health check as a restore test.
- Never production on an agent's authority, even with `Merge: reviewer` in the plan.
- Never widen the window to "while we're here".
