## feat/5314-task-card-optional-props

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

Inbound #5314: a hub that dropped task-card properties its card body already holds. One rule in Ian's
manual, and a pointer at each step that reads or writes the property.

### CREATE

- [x] Ian's manual: new rule *A task card's processed box, short text, SMART and person properties are optional*, readiness without SMART (#4683), the #5312 rule reads the subject relation (`Dossier` by default) and a body link for a person
- [x] `tasks-to-dossier`: without a processed box, processed means the closing log note (or dossier line) exists, and no box is written; Hard limits kept true
- [x] `task-phases`: no copy where the closing log note exists; without SMART the copy takes the original's `**Opdracht:**` line; short text may be absent
- [x] `inbox-sync` and `someday-round`: without a short text property the one line sits below `**Opdracht:**`; a person is a body link

### TEST

- [x] Diff read in full against the five asks of #5314; no em dash added; a hub that keeps the properties reads every step unchanged
- [x] The gates run in `ship-pr`

### DEPLOY: feat/5314-task-card-optional-props

A life hub can now drop a task card's processed box, short text, SMART and person properties, where the
card's body already holds the same facts. Without the processed box, a finished card counts as processed
once its closing log note exists; without short text or SMART, the one line and the recurring copy's
assignment come from the body's `**Opdracht:**` line; a person becomes a link in the body. The subject
relation may carry another name than `Dossier`. A hub that keeps these properties sees no change.

**Score:** 2

#### What makes this deploy extra special

A hub's cards stop carrying the same fact twice, in a property and in the body.

**Score:** 2

#### Pull Request

lifehub: a task card's processed box, short text, SMART and person properties optional

Plugins: dkj-specialists-lifehub

