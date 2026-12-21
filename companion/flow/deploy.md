# Phase: deploy

The irreversible phase. The agent holds the eyes; the human holds the hands. Unproven until a real deploy uses it.

Reads: the merged commit and image digest, the plan artifact, `~/.agent/templates/deploy.md` (the shape of the
file this phase writes), the project's runbook (`docs/runbooks/<action>.md`), `~/.agent/STATE.md`,
`~/.pi/agent/AGENTS.md`
Writes: `docs/plans/<slug>.deploy.md` (one instance per deploy), executed by the human, recorded with transcripts
Then: stop. Do not close out. Say "next: sdlc-maintain, if you want it".
Log: after every state change, append one line with
`~/.agent/bin/plan-check --log <plan> <phase> <event> [note]`. It writes `<plan>.log.md` beside the plan;
the plan itself is never edited, and `--index` shows the last event.

## Preconditions

A deploy does not start until all four are true, and each is a fact, not a promise.

1. **A window**, during which someone can watch for an hour. Not during a cron run, not at the end of a day.
2. **A pinned dump** when data changes: path, size, sha256. If it cannot be restored, there is no deploy.
3. **A named rollback**: the previous image tag or digest, and the command that puts it back.
4. **Human hands.** `ssh` and production access are never an agent's. The agent writes the artifact, predicts
   every number, and verifies after — the **Verifier** seat re-runs the read-only gates (health, counts, digests)
   once the human has applied, so the artifact is not one pair of hands confirming itself. A deploy has no PR and
   no reviewer: the transcript is the evidence, and a second run of it is the closest thing to a second reader.

## Steps

One unit per step; each has an observable output. `plan-check` validates the file, so the steps are written in
the plan schema, not as prose.

```
d1  which system am I on?        gate: curl $BASE/health -> build id and env name match the intent
d2  dump pinned                  gate: path + size + sha256 recorded; pg_restore --list -> N objects
d3  image actually live          gate: container digest == the merged commit's image, started AFTER the merge
d4  data dry-run                 gate: row counts per table, 0 writes
d5  apply                        gate: row counts equal the dry-run
d6  cold-start restore from d2   gate: service boots, row counts equal            <- this is the rehearsal
d7  the business number          gate: <query> -> the expected total
```

`d1` exists because "container running" is not "code live", and because a mock URL looks exactly like a real
one until you print it. `d3` exists because a deploy that reports success while running yesterday's image is
the most common silent failure.

## Exit gate

`d7` matches the predicted number, `d6` proved the pin restores, and the record is written with the transcripts.
Anything else is not a deploy: it is an incomplete attempt, and it says so in the record.

## Output artifact

The executed deploy plan plus a one-line record where the work lives (PR comment, card, `STATE.md`). Never an
edit of the change plan.

## Never

- Never apply without the pin, and never treat a green health check as a restore test.
- Never deploy to production on an agent's authority, even with `Merge: reviewer` in the change plan.
- Never widen the window to "while we're here".
