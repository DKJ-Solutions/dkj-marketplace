## feat/4803-conditional-store-grouping

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

Inbound #4803: a store may choose its grouping per row by the row's state. Doc-only: Ian's manual
defines the grouping table, and the three task skills read, write and move under it.

### CREATE

- [x] Ian's manual, *A store may declare a grouping*: the conditional grouping (grouping table, first
  match wins, a default), the read reaching every folder the table can select, and a move when a write
  changes which condition a row matches.
- [x] `tasks-to-dossier`: step 0 names the grouping, a new step 3.4 moves a processed card through
  `vault-move` after the log line and the tick, and the hard limits and the report admit the move.
- [x] `task-phases` and `inbox-sync`: a copied or new card lands in the folder its state selects.

### TEST

- [x] Read the diff against the issue's three asks; dropped a recovery clause in step 3.4 that step 1
  never fetches for. The gates run in `ship-pr`.

### DEPLOY: feat/4803-conditional-store-grouping

A life-hub store can now pick its folder per card by the card's state, through a grouping table in the
hub's settings: a condition (a checkbox set, a select value) mapped to a grouping, first match wins,
with a default for the rest. `tasks-to-dossier` moves a card into its new folder the moment it logs it,
through `vault-move`, so a processed task can go to a year folder while open ones stay grouped by area.
`task-phases` and `inbox-sync` write new and copied cards under the same table.

**Score:** 3

#### What makes this deploy extra special

A hub owner whose done tasks pile up between the open ones can have them filed away per year
automatically, without the open cards moving every day.

**Score:** 3

#### Pull Request

A store's grouping can depend on a row's state

