## docs/5258-hidden-reminder-no-dossier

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

### CREATE

- [x] Ian's manual: a new rule beside the plans-colour rule, a hidden recurring reminder (`Hidden: true`) needs no `Dossier` and gets no subject page; its explanation goes in the event body
- [x] `agenda-sync`: a hidden row keeps `Dossier` empty and the sync creates no subject page for it

### TEST

- [x] The two passages cite each other by rule name; no other lifehub page made a subject page for a reminder

### DEPLOY: docs/5258-hidden-reminder-no-dossier

In a life hub, a hidden recurring reminder (an event marked `Hidden: true`, such as an hourly exercise
nudge) no longer needs a subject page: Ian and `agenda-sync` leave its `Dossier` empty and put its
explanation in the event itself, so no fake chapter is created for a daily nudge.

**Score:** 2

#### What makes this deploy extra special

No subject page exists only to satisfy a required field.

**Score:** 2

#### Pull Request

A hidden recurring reminder needs no Dossier page

