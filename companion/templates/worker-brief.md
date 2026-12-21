# Worker brief (copy, fill, send as the spawn prompt)

A worker only needs six things. If one is missing, it improvises — and improvising is what
breaks. Never say "see the fan-out skill"; the worker does not read skills, it reads this.
Dispatcher: pass the seat's model explicitly at spawn (from `~/.agent/models.md`) — never inherit the
session default, or the main-session model silently becomes the worker.

```
Goal: <what changed for the user, one sentence>

Files you may touch: <exact paths, or path:line>
Do not touch: any other file, another unit's test, or git history.

Check (must fail before your edit, pass after):
  <one exact command>
  <the result line you expect>
Run only this narrow check while you work. The full suite runs once after the wave (Verifier's job) —
not per edit. Prove the check can fail: revert your whole diff, run it (expect fail), restore, run again.

Commit when the check passes, on branch <branch>:
  Role: worker (<unit id>)
Do not set user.name or user.email — the folder config handles identity.
Do not push. Do not open a PR. Do not touch production.

Return: the diff, the command output, and the line from before your edit.
No summary of intent. If a file outside your set needs a change, stop and report it.
```

## What each line protects

| Line | What breaks without it |
| --- | --- |
| explicit `model:` at spawn | the session default (main-session model) silently becoming the worker |
| `Files you may touch` | out-of-scope edits, two workers on one file, a silent conflict |
| `Check` | "done" as prose; a worker grading its own work |
| whole-diff revert | a gate that passes either way proves nothing (per-finding probes are the reviewer's, not yours) |
| `Role:` trailer | nobody can tell which seat wrote the commit |
| no `user.email` | a local pin splits the history between two addresses |
| `Do not push` | a worker opening a PR nobody read |
| `Return` | a summary of intent instead of evidence |
