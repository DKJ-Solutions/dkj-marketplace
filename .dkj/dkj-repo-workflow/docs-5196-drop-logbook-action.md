## docs/5196-drop-logbook-action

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

Inbound #5196: the consumer hub dropped the Logbook field `Action` a day after adding it. Take the
action property out of Ian's manual and the five skills #5192 gave it to; `Event source` stays.

### CREATE

- [x] Ian's manual: the rule names the event source alone, and says why there is no action property
- [x] `inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `tasks-to-dossier` fill the event source only

### TEST

- [x] No `Action` property reference left under `plugins/` outside the manual's note on why it went

### DEPLOY: docs/5196-drop-logbook-action

The life hub's Logbook writers no longer fill an `Action` property; `Event source` stays, and a log
that already carries an `Action` value keeps it (#5196, reverting that part of #5192).

**Score:** 2

#### What makes this deploy extra special

A hub owner who dropped the `Action` column no longer sees skills write a field the schema lacks.

**Score:** 2

#### Pull Request

Drop the Logbook field Action again

