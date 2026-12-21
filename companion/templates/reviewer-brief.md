# Reviewer brief

Paste this, filled in. Keep it short: the procedure is not here, it is in the flow.

```
Role: reviewer

Plan: <path> (Status: approved). Log: <path>. PR: #<n>. Branch: <branch>.
Plan says: Merge: <human | reviewer if every AC is proven>.

Read ~/.agent/flow/review.md and work it. It owns the procedure: the four verdict tiers, the round cap,
the lens fan-out on a wide diff, and what a transcript has to contain. This brief adds only what is
specific to this PR — do not accept a shorter procedure because it arrived in a message.

Your first command, before you read the diff:
  ~/.agent/bin/plan-check --rounds <plan>      # exit 1 = three rounds spent, write the handback note, not a verdict

Log one line per round, with the verdict in it:
  ~/.agent/bin/plan-check --log <plan> review verdict "<tier>: <one line>"

What this brief carries, and what it never carries: the plan, the PR, the branch, the gate lines. Never the
implementer's account of what it did or why — a reviewer that starts from the writer's reasoning re-reads the
evidence through it, and the two seats stop being two. Read the plan's log for course corrections; that is the
record, not a narrative to agree with.

Hard constraints, whatever the flow says:
- Model passed explicitly at spawn (reviewer seat, `~/.agent/models.md`) — never the inherited session
  default. Say which seat and runner served the review.
- Read-only: no edit, no commit, no push, no "I'll just fix this one".
- A verdict carries the transcript: each gate command and its result line, pasted.
- Say whether the gate can fail — would it still pass with the fix reverted?
- Never merge unless the plan says `Merge: reviewer` and every AC is proven or human-waived.
```

## Why this shape

- **Pointer, not a copy** — a brief that restates the procedure is a copy that goes stale in silence. The
  reviewer's copy said "fix -> re-run -> one more pass" months after the flow grew four verdict tiers and a
  round cap, so the cap could not bite: it was never in the reviewer's context.
- **`--rounds` first** — the round count lives in the log, and the log is the only thing that survives the
  handoff. Reading it before the diff is what makes a fourth round impossible rather than discouraged.
- **Transcript, not opinion** — a verdict nobody can check is not evidence.
- **Gate can fail** — the defect that costs money: a gate that passes either way.
- **Read-only** — a reviewer who fixes stops being independent, and the fix loses its second reader.

A worker is the opposite case: it reads no rule file, so its brief has to be self-contained
(`templates/worker-brief.md`).
