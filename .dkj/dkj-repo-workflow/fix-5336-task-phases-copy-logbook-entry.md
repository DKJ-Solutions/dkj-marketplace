## fix/5336-task-phases-copy-logbook-entry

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

Inbound #5336, verified on pickup: Ian's manual (*Creating a task card writes a Logbook entry*, #4982)
requires the entry from every card-creating skill, `inbox-sweep` and `inbox-sync` write it (#5090), and
`task-phases` step 3 wrote none while its hard limits forbade it. The issue asked for `About` to link the
copy *and its subject*; the manual (#4986) names the card alone as the subject, so the copy follows the
manual and the dossier link stays on the copy itself.

### CREATE

- [x] `task-phases` step 3.4: the copy's task-added Logbook entry, in the same form as `inbox-sweep`'s, with carrier `task-phases` and the trail line in the copy; step 3.5 reads it back
- [x] The hard limits name the new write and the Logbook as a place it writes to

### TEST

- [x] Read against `inbox-sweep` step 3 and `inbox-sync`: the same properties, issue numbers and trail rule; a copy step 3.1 found existing gets no entry, as `inbox-sweep` gives a found card none
- [x] Skill page only, no script: `ship-pr`'s gate checks the links and the plugin integrity

### DEPLOY: fix/5336-task-phases-copy-logbook-entry

`task-phases` now writes a *task added* Logbook entry for each recurring copy it creates, where the hub
keeps an updates store, with carrier `task-phases` and a trail line in the copy, as Ian's manual already
required of every skill that creates a card (#5336). Its hard limits name the write.

**Score:** 2

#### What makes this deploy extra special

A life hub owner's yearly, monthly and other recurring copies now show up on the Logbook timeline like
every other new card, so the issues sweep no longer has to add the entry by hand. Where the carrier
property has a choice list, `task-phases` may need adding to it.

**Score:** 2

#### Pull Request

task-phases: a recurring copy writes its task-added Logbook entry
