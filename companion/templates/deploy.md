# Deploy artifact: <plan>.deploy.md

One file per deploy instance, written before the window and filled in by the human as it runs. This is where an
acceptance criterion goes when the PR head cannot prove it — a tag, a staging install, a credential, a restart, a
node, someone's click. It is not part of the plan and it never gates a merge.

Copy the shape of an existing file in the repo before inventing one.

```
# <date> <what changes, in one line, in the user's words>

Target: <branch> `<sha>` on <staging|production>. <what is explicitly not touched>.
Plan of record: <docs/plans/<slug>.md | none>. Skill: `sdlc-deploy`.

**Who runs what.** <whose hands this is, quoted. A deploy the agent runs alone is not a deploy.>

## Status

| Gate | What | State |
| ---- | ---- | ----- |
| d1 | which system am I on, and which build is live before the change | pending |
| d2 | the dump is pinned (name, bytes, sha256) | pending |
| d3 | the image matches the merged commit | pending |
| d4 | data dry-run | pending |
| d5 | apply | pending |
| d6 | cold-start restore from d2 | pending |
| d7 | the business number | pending |

## d1 — <what this gate proves>

```
$ <command>
<result line, pasted>
```

## Rollback

<the action that returns to the pinned dump and image, and who is allowed to call it>
```

## Rules

- **One file per deploy.** Re-running next week is a new file with a new date, not an appended section: an
  artifact that grew two histories cannot be read as a record of either.
- **A gate's state is `pending`, `done`, or `failed`** — never "probably fine". `done` carries the transcript line
  that proves it.
- **The AC that moved here** keeps its identifier (`AC3`) next to the deploy gate that now proves it, so a plan's
  AC list and this file can be read against each other.
- **Nothing here blocks a merge.** If a step must happen before the merge, it is not a deploy step — it is proof
  the PR can carry, and it belongs back in the plan.
- Deleting this file is the human's call only, after the window closes and the business number is recorded.
