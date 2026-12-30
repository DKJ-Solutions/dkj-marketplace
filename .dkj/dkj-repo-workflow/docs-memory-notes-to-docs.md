## docs/memory-notes-to-docs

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

Six memory notes were held on one machine. Four were already in the docs in full: professional Figma work and
the wireframe that leads (#4018, #4418, the UX and graphic designers' manuals), tokens only and the 60-30-10
groups (the brand book README). Two left a gap, and this branch fills it.

### CREATE

- [x] Brand book README: element names never stand in `Scale`, and the typeface has its own `Font` collection
- [x] The decision and review sweeps read the repo's facts for accounts that are one decider
- [x] `this-repo.md` declares that for the three owner accounts
- [~] The note's "claim checks" half: dropped, because #2197 measured that reading a second account as one's own duplicates work

### TEST

- [x] Each note compared line by line with the docs that own its subject
- [x] Copy edit and security review of the diff

### DEPLOY: docs/memory-notes-to-docs

The lessons that only lived in memory notes on one machine are now in the docs. A decision parked on any of this
repo's three owner accounts is put to whoever runs the sweep instead of being skipped, and the brand book README
says which names belong in the Figma `Scale` and `Element` collections.

**Score:** 2

#### What makes this deploy extra special

A repo whose developers hold more than one account can declare them one decider in its own facts, and the decision
and review sweeps then stop skipping issues parked on the other account. Without that declaration nothing changes.

**Score:** 2

#### Pull Request

The last lessons kept in memory notes move into the docs

