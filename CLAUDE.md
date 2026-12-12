# Rules for agents in this repo

Repo-specific only. The invariants every project shares are in `~/.pi/agent/AGENTS.md`; models, seats and
prices in `~/.agent/models.md`; phase procedures in `~/.agent/flow/`. This file cites them, never restates
them. It is human-curated: an agent may not rewrite a rule here on its own.

1. **FINDINGS is the source, and it is hedged.** These rules come from [docs/FINDINGS.md](docs/FINDINGS.md).
   Do not add a cause, a frequency or a certainty the source did not state; where it says directional, say
   directional.
2. **Done-gate template.** `knowledge/templates/done-gate.md`. Report commands actually run separately from
   existing coverage, and never verify your own work — name the commands so someone else can re-run them.
3. **Claude seats get self-contained briefs.** A Claude Code tab on another machine (advisor, reviewer)
   cannot read this repo's skills; a local one can — the skills are symlinked into `~/.claude/skills/`.
   Remote briefs still carry the task, the files, the proof table and what to answer. Never "see the skill".
4. **The fan-out contract** is `docs/FINDINGS.md` workflow 3: disjoint file sets, waves of 3–5, serial merge,
   the auditor re-running each wave's gates. The dispatch procedure is `~/.agent/flow/implement.md`.
