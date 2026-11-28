---
name: docs-sync
description: Move what a team learned into the document that owns it — each finding, decision, rule, runbook, glossary term, open question and finished-run record goes to exactly one home with a citation, and no fact is copied twice. It learns the repo's own docs shape first, checks whether the claim is already written, reports before writing, and writes only after the user says go. Use this whenever the user says "sync the docs", "file these findings", "put this in the docs", "where does this belong", "the findings file is a pile", "that decision was only in chat", "someone answered this in the PR", "we already answered this once", or after a session, an issue thread or a review in which decisions and answers arrived outside the docs — even when they do not name this skill.
---

# docs-sync

What a team learns lands in the wrong places. A findings file grows into a raw pile, a decision is made in a chat,
an answer arrives as an issue comment, a question gets answered in passing. Six months later nobody reads a chat, and
the same question is asked again. This skill moves each item into the document that owns it, with a citation.

The repo's docs shape wins over any template here, including this one. When they disagree, follow the repo.

## Step 1. Learn this repo's docs shape first

Read the docs index (`docs/README.md`, `docs/MANIFEST.md`, or whatever the repo uses), one or two existing files to
copy their format, the numbering convention, the log file (`docs/log.md` or similar), the records or decisions
folder, the templates, and the naming of existing files.

| Look for | If it is missing |
|---|---|
| Docs index | Find the file that links the others. If there is none, the new file gets no row, and the report says that |
| Numbering (`00-…`, `NN_`, `01-`) | Use the numbering of the neighbouring files. Never invent a scheme |
| Log file | One log entry cannot be made. Note it in the report; do not create the file unasked |
| Records or decisions folder | Use the nearest equivalent. If there is none, put decisions in the questions file and ask |
| Templates | Copy the shape of the closest existing file of the same kind |
| Naming (`<date>_<topic>.md`) | Match the newest file of the same kind, in the same place |

If the repo has no docs tree at all, propose the smallest one that fits this repo's size — a single `docs/` with an
index, a decisions file and a questions file is enough for a small repo — and ask before creating it. Never import a
structure from another project.

Done when you can name the index, the log, the records folder and the naming rule, and each is either read or
recorded as missing.

## Step 2. Collect the sources

- The findings file (`docs/FINDINGS.md` or its equivalent).
- Decisions recorded in `~/.agent/STATE.md`, an ADR folder, or a decision register.
- The current conversation: decisions the user made in it, and the reasons they gave.
- Answered questions in issues and pull-request comments. Use `gh` only when `command -v gh` prints something; when
  it prints nothing, name those sources as unavailable rather than guessing what they said.
- The records folder for evidence of finished runs.
- The project's `AGENTS.md` or `CLAUDE.md` rules.

Done when each source is either read or recorded as unavailable, with the reason.

## Step 3. Sort each item into exactly one home

| Kind of item | Its home | The form it takes there | What it must cite |
|---|---|---|---|
| A decision with an owner | The decision record or ADR | One decision, its date, who decided | The role that decided it, and the thread or record it came from |
| A fact with proof | The findings file | A dated entry | The command and its result line, or `file:line` |
| A rule that must hold for every future change | The rules file (`AGENTS.md` / `CLAUDE.md`) | One line, imperative | Nothing, if it stands alone |
| A how-to a person will repeat | A runbook | Numbered steps | The file or script each step touches |
| A term with two meanings | The glossary | Both meanings, told apart | The place each meaning is used |
| An open question nobody answered | The questions file | A question, and who must answer it by role | The source that raised it |
| The evidence of one finished run | The records folder | A dated record | The commands run and their result lines |

One home per item. If an item fits two rows, take the row with more authority behind it — a decision over a fact, a
ratified rule over a how-to — and cite the other place in one line.

## Step 4. Check before writing

Search `docs/` for the claim before you write it: the term, the scenario, the number. Not the whole sentence.

- If it is already there, cite `path:line` and skip it. Say "already at" in the report, never rewrite the sentence
  to look tidy.
- A doc that restates the findings file is a second source of truth and will drift. Write that in one sentence in the
  file, so the next reader knows which one owns the claim.
- Nothing is copied wholesale. The findings file stays the raw pile; `docs/` gets the readable version, with a link
  back.

Done when every item has either a `path:line` hit or a reason it is new.

## Step 5. Keep the repo's conventions

A new doc takes the repo's numbering, its frontmatter or header, a row in the index or manifest, and one entry in the
log file. A new doc without its index row is invisible, so it is not done. Match the column names and status words of
the file you add to; do not introduce a column the other rows do not have.

## Step 6. Report first, write after go

Write the report in chat as one table, then stop:

| Item | Home | `new` or `already at path:line` |
|---|---|---|

Add one line per source that was unavailable, with the reason. End with: "Say go to write these, or tell me what to
change." Change no file before go: the sort is a judgement the user must see.

After go: write the items, then run the repo's own docs check if it has one (`package.json` script, `make docs`, a
script under `scripts/`) and report its result line. Do not commit, push or open a pull request unless the current
message asks for that.

## Rules

- **Authority.** An answer the user gives in a chat is the user's direction. It is not another role's ratification.
  Write it as a direction, and note which role must confirm it. Never write that an approval happened.
- **Strength.** Keep every hedge at the strength it had. "Believed", "estimated", "one person's guess" stay that
  way. A finding without its proof is not a finding.
- **Never rewrite** a ratified decision, a signed clause or an append-only log to make it tidier. A conflict goes in
  a finding, with both sides quoted and cited.
- **One home.** An item in two docs will disagree with itself within a month.
- **No names.** Cite a role, not a person, in anything that ships.
