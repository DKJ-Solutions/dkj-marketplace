## feat/5318-task-title-imperative-sentence

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

Inbound #5318, as revised in its same-day comment: the consumer's owner moved from the infinitive to the
imperative, read as a grammatical sentence, for the title and the `**Opdracht:**` line.

### CREATE

- [x] Ian's manual, task-card title rule: imperative, grammatical sentence, separable particle at the end, examples swapped; the `**Opdracht:**` line takes the same form
- [x] inbox-sync title bullet and task-phases copy step follow (the copy keeps the whole sentence)

### TEST

- [x] No mention of the infinitive form left in the plugins besides the rule's own Why; `ship-pr` runs the gates

### DEPLOY: feat/5318-task-title-imperative-sentence

A life hub's task cards are now titled as an imperative that reads as a sentence (`Dien de BTW-aangifte
Q4 2026 in`), not as an infinitive followed by a noun phrase (`Indienen BTW-aangifte Q4 2026`). The card's
`**Opdracht:**` line takes the same form, and a recurring copy keeps the whole sentence.

**Score:** 2

#### What makes this deploy extra special

New task titles read as plain language instead of telegram style.

**Score:** 2

#### Pull Request

lifehub: a task title is an imperative that reads as a grammatical sentence

