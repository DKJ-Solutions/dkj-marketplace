## docs/4919-logbook-time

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

Inbound #4919: a logbook (updates store) row fills its time property whenever the source carries a time. Measured in a consumer hub: 6 of 462 rows had it.

### CREATE

- [x] Ian's manual: a new bullet under *Every dossier event becomes a dated Update*. Every writer fills the store's time property (its name the hub's) as local `"HH:MM"` from the mail's sent time, the event's start or the moment the owner names; a source without a time leaves it out.
- [x] `inbox-sweep` step 3: an Update carries the mail's sent time, or the start of the event the mail announces.

### TEST

- [x] Docs only. Verified the issue's list of writers against the skills: `tasks-to-dossier` writes a log line in the dossier body, not an updates-store row, and `ai-radar` writes items on topic pages, so neither writes a row with a time property; the manual's rule covers the place-in-hub chain. The gates run in ship-pr.

### DEPLOY: docs/4919-logbook-time

Lifehub: an Update (a logbook row) now carries the time of day whenever its source has one: a mail's sent time, a calendar event's start or the moment the owner names, written as local `"HH:MM"` in the store's time property beside the date. A source without a time leaves it out. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), and `inbox-sweep` fills it from the mail (#4919).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner reads when something happened, not just on which day.

**Score:** 2

#### Pull Request

Lifehub: a logbook row carries the time of day whenever its source has one

