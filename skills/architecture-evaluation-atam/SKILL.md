---
name: architecture-evaluation-atam
description: Interrogate one design doc, architecture, plan, workflow, pull request or folder until its risks, tradeoffs and undecided parts are written down with evidence, and produce the dated verdict report that verdict-triage files. It picks 3-5 quality attributes, turns them into measurable scenarios in a utility tree, reads the subject for its components, connectors, state and already-made decisions, runs short grill rounds and a pre-mortem, and sorts the result into sensitivity points, tradeoff points, risks, non-risks and unanswered questions. Use when the user says "evaluate this architecture", "ATAM this", "stress test this design", "grill this doc", "pre-mortem this plan", "what are the risks here", "is this design sound", "what did we never decide", "interrogate this PR", "review this folder's design", or points at a design doc, a plan or a workflow and asks what could go wrong with it — even when they do not name this skill.
---

# architecture-evaluation-atam: grill the design until the risks are written

This skill produces the verdict. `verdict-triage` files it. Half of an evaluation is the user's answers, so the
grill rounds are the work, not the prose.

Terms, used only where they do work: **quality attribute**, **scenario** (stimulus, response, measure), **utility
tree** (attribute → refinement → leaf scenario), **sensitivity point** (one decision swings one attribute),
**tradeoff point** (one decision swings two attributes in opposite directions), **risk**, **non-risk**, **unanswered**.

## Step 0. Subject, people, box

Name one subject: a document, a flow, a pull request, one folder. "The whole app" is cut to one flow or one doc
first. List the roles who can answer (the CTO, Product, Delivery, the operator) and the time box for one session,
usually 60 to 90 minutes.

Done when one sentence names the subject, its path, and who answers.

## Step 1. Pick 3-5 quality attributes

Take them from the subject's own docs when it has them: a PRD, a decision record, `docs/`, a risk table. Otherwise
ask which 3-5 matter and why.

A vague attribute is rejected until it has a measure. "Scalable" is refused. "Restores a backup in under 30 minutes
from the console" is accepted.

Done when each attribute carries one number, one bound or one named person's expectation, with its source.

## Step 2. Build the utility tree

Each attribute refines into the concrete scenarios that would prove it, and each leaf is measurable or marked
unmeasurable on purpose.

| Attribute | Refinement | Scenario (stimulus → response) | Measure | Evidence today |
|---|---|---|---|---|
| Recoverability | Restore to a node | Node dies → operator restores from the console | 30 min | none, believed by Delivery |

Done when every leaf has a measure or the word unmeasurable, and the Evidence column says what exists now.

## Step 3. The evidence pass

Read the subject for four things, and cite `file:line` for each:

1. The components and what each owns.
2. The connectors between them: a call, a queue, a write, a retry.
3. The state that owns each invariant: who writes it, who reads it stale.
4. The decisions already made, and where they are written.

A design claim with no citation is a question for Step 4, not evidence. Mark the rest "not verified".

Done when each of the four lists has entries or the words "none found" with the search that found none.

## Step 4. The grill rounds

One list of at most 5 questions per round, then wait for the answers. Do not generate the answers yourself.

Question shapes that find the real risks: what happens on the second failure; which of two writes wins; what the
operator sees when it breaks; who is told, and when; what the measured bound is and where it is written; what
happens when this queue backs up; who can undo this.

Record every answer with its source and strength: settled by an owner, the user's role direction, one person's
estimate, or believed.

Done when the risk list stops growing and the new questions are the same three asked differently.

## Step 5. Sort into the ATAM outputs

| Output | Means | Needs |
|---|---|---|
| Sensitivity point | One decision swings one attribute | The decision, the attribute, the citation |
| Tradeoff point | One decision swings two attributes in opposite directions | Both attributes, which wins today, who chose that |
| Risk | A decision that threatens an attribute | The attribute, the evidence, the scenario it breaks |
| Non-risk | A suspicion the evidence killed | The reason, so nobody raises it again |
| Unanswered | A question nobody could answer in the box | Who could, and what would settle it |

Done when every row has its attribute and its evidence, and no risk is written without both.

## Step 6. Pre-mortem round

Ask: "it is six months from now and this failed badly, the three plausible stories". Write three. Each becomes a
risk with evidence, or a non-risk with the reason it cannot happen here.

Done when each of the three stories is sorted, none left as a mood.

## Step 7. The verdict

One rating per attribute with its reason, never a rating alone. Then the top 5 changes, ordered by which one would
change the verdict most. Then what this evaluation did not cover.

## Step 8. The report

Write in chat first, in these sections, with these exact headings so `verdict-triage` can sort it:

```
## Date and subject
## Scope and what was left out
## Attributes and scenarios
## Sensitivity and tradeoff points
## Risks
## Non-risks
## Unanswered
## Not covered
## Next evaluations
```

End with: say go to record it, or tell me what to change. Write the file only after the user says go.

## Rules

- An interactive evaluation is mostly the user's answers. Quote them, do not paraphrase them into certainty.
- A rating without its reason is deleted, not softened.
- Keep every hedge at its strength: "believed", "not verified", "one person's estimate" stay as they are.
- Never edit a ratified decision or a requirement to make the verdict tidy. A conflict is a finding.
- The report is a snapshot with a date. It does not update itself later.
- Cite `file:line`, or a command with its result line. Never say a test passed that you did not run.
- Plain words. Never write a person's name: use the role (the CTO, Product, the operator).
