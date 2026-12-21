# Plan: <the outcome, one line — not the activity>

Status: draft
Phase: plan
Type: feature
Merge: human
Approve: draft
Reviewed: none (validator only)
Waivers: none

Scope: <repo(s)>, base <branch>. Out of scope: <what this plan does not touch>.
Do not touch: <files, folders, migrations, env, other teams' code>.

## Units

One unit per file set. File sets never overlap. Every unit has a goal and a gate, and a gate is not used
until it has been seen red once. 2-5 units is one wave; more than 5 is two.

### u1 — <the outcome this unit delivers>
- files: `path/a.ts`, `test/a.check.js`
- goal: <one line: what is true after this unit>
- gate: `<command that must fail now and pass later>`
- red <date>: `<the result line it printed while the bug was present>`
- green: `<the result line that proves it fixed>`

### u2 — <the outcome this unit delivers>
- files: `path/b.md`
- goal: <one line>
- gate: `<command>`
- red <date>: `<red line>`
- green: `<green line>`

## Acceptance

Observable outcomes a person could check, not activities. `proof` is one of: a unit gate, `human — <where to
look>`, or `not verified — <reason>`. The last two block merge unless the human writes a waiver above.

**An AC must be true at the PR head, before merge, provable by one person alone from the checkout.** Three tests,
and an AC that fails any of them is not an AC:

1. **Does the proof exist right now?** `production needs tag v0.4.0`, "the release is published", "staging answers
   200" — none of those exist until after the merge, so checking them means merging first and calling the AC
   satisfied afterwards. That is decoration on a decision already taken.
2. **Does it need anyone else?** a CTO's click, an owner's install, a customer's reply, a ticket moved — a merge
   that waits on another person is not a merge the reviewer can approve, it is a promise that someone will.
3. **Can one person run it, alone, in this checkout?** If the answer is a shell command, it is a `proof: uN gate`.
   If the answer is "look at this screen", it is `proof: human — /route at 1280x800`. There is no third kind.

What fails those tests is a **deploy step** — it belongs in `<plan>.deploy.md`, is proven by `flow/deploy.md`, and
can be true or false independently of the merge. `plan-check` errors on it here, in both shapes: the vocabulary
of later (`tag`, `release`, `deploy`, `staging`, `notified`, `owner`, `sign off`, `after merge`) and any proof
that is neither a unit gate nor a screen.

### AC1 — <what a user can now do or see>
- proof: u1 gate
- covered: <what the gate actually exercises>
- not covered: <what it does not — a reviewer reads this line first>

### AC2 — <what a user can now do or see>
- proof: human — <screen, report, or PRD section>
- covered: <what was looked at>
- not covered: <what was not, and why>
