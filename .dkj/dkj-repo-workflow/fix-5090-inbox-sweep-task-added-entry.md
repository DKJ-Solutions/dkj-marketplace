## fix/5090-inbox-sweep-task-added-entry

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

Inbound #5090: `inbox-sweep` creates task cards but its step 3 never says a new card gets the
*task added* Logbook entry, nor its origin. `inbox-sync` spells it out. Verified on the tree: the
origin rule in `inbox-sweep` covers only an Update that records a mail's fact.

### CREATE

- [x] `inbox-sweep` step 3.3 gains the new-card Logbook bullet, mirroring `inbox-sync`'s: one
      *task added* action Update, origin `inbox-sweep`, location, the card in `About`, trail line on
      the card; a card that already existed and is added to gets no second entry.

### TEST

- [x] Read back against `inbox-sync`'s bullet: same properties and the same manual rules cited
      (#4982, #4985, #4986, #4988, #4990, #5006). Doc-only change; the gates run in ship-pr.

### DEPLOY: fix/5090-inbox-sweep-task-added-entry

`inbox-sweep` now writes a *task added* Logbook entry when it creates a task card, the way
`inbox-sync` already did (#5090): one action Update with the card in `About`, the origin
`inbox-sweep` (not a session's), the Logbook location, and a trail line on the card. Before, the
skill named the origin only for an Update that records a mail's fact, so a sweep could skip the entry
for a new card or log it under a session's origin.

**Score:** 2

#### What makes this deploy extra special

A hub owner can now see in the Logbook which cards the inbox sweep made, the same as for cards from
the inbox sync.

**Score:** 2

#### Pull Request

inbox-sweep writes the task-added Logbook entry for a new card
