## feat/5408-one-card-per-matter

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

- [x] Ian's manual: new rule *One matter is one card*: compare on the matter, not only the Mail ID;
  same matter adds to the card and its Mail ID; uncertain still one card; a separate step gets a
  distinguishing title; an irregular recurring matter carries month and year in its title; an existing
  duplicate is merged, relinked and moved to the trash, never closed, and an unattended run only reports it.
- [x] `inbox-sync`: step 3 becomes *One card per matter* with a new step 3.1b; a Mail ID may hold several
  thread ids; the hard limit "never change an existing card" gains exactly that append-only exception;
  the report names updated cards and found duplicates.
- [x] `inbox-sweep` step 3.1 matches a task card on the matter too, and reports existing duplicates.

### TEST

- [x] Docs only, so `ship-pr`'s gate checks links, provenance and integrity. Read the changed inbox-sync
  step 3 back: steps 3.1, 3.1b and 3.2 are cited consistently with the hard limits and the report.

### DEPLOY: feat/5408-one-card-per-matter

Two mails about one matter, sent in separate threads, now give one life hub task card instead of two.
`inbox-sync` and `inbox-sweep` compare a new mail with the open cards on the matter, add it to the card
that is already there, and keep both thread ids in its Mail ID.

**Score:** 3

#### What makes this deploy extra special

Your task list no longer fills up with pairs of cards for one order or one reminder. Where two cards
already exist on one matter, the runs name them in their report. Ian merges them on your word and moves
the duplicate to the trash instead of closing it.

**Score:** 3

#### Pull Request

lifehub inbox-sync: two mails about one matter give one card, not one card per thread

