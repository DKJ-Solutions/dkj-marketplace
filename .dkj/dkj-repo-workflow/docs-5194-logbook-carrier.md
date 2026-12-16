## docs/5194-logbook-carrier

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

Inbound #5194: a consumer hub renamed the Logbook field `Origin` to `Carrier`. Rename it in Ian's
manual and the five skills that write Logbook notes; same values.

### CREATE

- [x] Ian's manual: the origin rule becomes the carrier rule, with the event/arrival pairs and the old name
- [x] Ian's manual: the event-source example reads `Claude`, the consumer's current value (#5192 follow-up)
- [x] `inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `tasks-to-dossier` write the carrier property

### TEST

- [x] No `origin` property reference left in `dkj-specialists-lifehub` outside the manual's note on the old name

### DEPLOY: docs/5194-logbook-carrier

The life hub's Logbook property that records what brought a log into the hub is now the carrier
property (`Carrier` by default, formerly `Origin`), in Ian's manual and every skill that writes a
Logbook note; the values are unchanged (#5194).

**Score:** 2

#### What makes this deploy extra special

A hub still on `Origin` renames the property once and keeps its values; new logs then fill `Carrier`.

**Score:** 2

#### Pull Request

Logbook field Origin is renamed Carrier

