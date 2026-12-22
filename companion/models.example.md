# Models and seats (example — copy to ~/.agent/models.md and fill in)

The only place a model id, a price or a fallback should be written. Skills and flow files cite
this file by seat name; they never name a model. Replace every `<...>` with a model you can
actually run. Cheap seats do the volume; the reviewer seat needs a *separate context*, not an
expensive model.

## Seats

| Seat | What it does | Runner + model | Fallback |
|---|---|---|---|
| Main session | reads gate lines, decides, dispatches. Does not implement | `<provider>/<cheap-reasoning-model>`, low effort | — |
| Coordinator | holds only the queue table (plan, file set, status, pair slot), assigns plans to free pairs, owns `STATE.md` and merges. Thin context by design: never reads diffs or plan bodies, so anything it spawns inherits little | the human, or a main session kept to assignments only | — |
| Foreman | per-plan dispatcher (one session per wave, seeded from `templates/spawn-foreman.md`): runs `flow/implement.md` for its plan, spawns workers/verifier, reads gate lines, writes only its plan's log. Paired with a reviewer by assignment, never by shared session | `<provider>/<cheap-reasoning-model>`, low effort (Main session row) | — |
| Reviewer | one instance per verdict, spawned by the Coordinator (never the foreman), fresh context seeded from files. Independent read of a PR vs its plan; never the writer's context | `<provider>/<small-fast-model>`, high effort | `<provider>/<another-small-model>` |
| Advisor | one call, grills a plan before approval — a comment, never a gate | `<provider>/<small-fast-model>` (or the human) | none required |
| Verifier | re-runs every gate, returns lines verbatim, proves never fixes | `<provider>/<cheapest-model>` | — |
| Worker | one unit, one diff, one gate line | `<provider>/<cheapest-model>` | — |
| Worker, surgery | a fix inside a big shared component; inherits session model | same as main session | — |
| Explore / research | scans, reads, reports | `<provider>/<cheapest-model>` | — |

## Rules

- Every spawn passes its seat's model explicitly (`model:` at spawn, or the agent file's
  frontmatter) — never the session default, or the main-session model silently becomes the
  worker or reviewer.
- A separate context is the reviewer requirement, not a different model family. Same-family
  review catches misfacts; say so when it is the only check available.
- No escalation rung: a failed round returns to the worker with the failing gate line
  (max 3 rounds), then the human decides. A stronger model does not fix a broken gate; the brief does.
- Record your own prices here if you track them; this example deliberately ships none.
