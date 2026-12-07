## docs/4917-yearly-book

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

Inbound #4917, decided by the owner on 2026-12-07: a book for work that comes back in a fixed cycle carries the year in its title, one book per year, so a recurring book ends, takes its outcome colour and is archived. Builds on #4913 (a card is always a chapter of a book).

### CREATE

- [x] Ian's manual: a new bullet under the card-chapter rule. The year comes from the chapters' `Date`; after the year's last chapter the book takes `Fulfilled` and is archived, and the next year is a new book beside it under the same container. A one-off story carries no year even when its end is unknown; the test is repetition, not the end.
- [x] `task-phases` step 3: the yearly copy is a chapter of the book of its new deadline's year, created beside the original's book (same container, same Tension) when it does not exist yet.

### TEST

- [x] Docs only. Reviewed the diff against the issue; no other lifehub skill creates recurring cards from a template (`agenda-sync` writes agenda rows, not task cards). The gates run in ship-pr.

### DEPLOY: docs/4917-yearly-book

Lifehub: a book for cyclic work (monthly, quarterly, yearly) now carries the year in its title, one book per year, taken from the `Date` of its chapters. After the year's last chapter the book takes its outcome colour and is archived, and the next year starts a new book beside it under the same container; a one-off story carries no year, even when its end is unknown. `task-phases` puts a yearly card's copy in the book of its new year, creating that book where needed. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4917).

**Score:** 3

#### What makes this deploy extra special

A recurring book in a life hub now ends every year with an outcome colour worth looking back on, instead of growing forever until the folder limit flags it.

**Score:** 2

#### Pull Request

Lifehub: a book for cyclic work carries the year in its title

