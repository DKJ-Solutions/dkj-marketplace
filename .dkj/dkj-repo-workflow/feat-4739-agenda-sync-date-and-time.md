## feat/4739-agenda-sync-date-and-time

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

Inbound #4739: in a vault, `agenda-sync` wrote a timed event's Datum as a UTC datetime, which mixes types
in a property the vault shares with plain-date databases. The consuming hub decided Datum stays a date
and the start time goes into its own property. The only place that rule lives is `agenda-sync/SKILL.md`
line 81 (grep on `is_datetime`, `datetime` and `Tijd` across the lifehub plugin found no other).

### CREATE

- [x] `agenda-sync/SKILL.md`: step 0 names the time zone and the time property (default `Tijd`); the
  columns list Tijd; step 2's Datum rule splits vault (date + `"HH:MM"` local time, key dropped for an
  all-day event) from Notion (unchanged, unless the settings name a time property there); the update row
  compares Datum and Tijd in that form so a run never flips a row back to a datetime.

### TEST

- [x] A skill page has no test suite; the change is prose read by the model. `ship-pr`'s gate checks the
  plugin's integrity and the doc links.

### DEPLOY: feat/4739-agenda-sync-date-and-time

In a markdown vault, `agenda-sync` now writes **Datum** as a plain date and a timed event's start time in
its own property (`Tijd` by default, `"HH:MM"` in the settings' time zone), so the Agenda no longer mixes
datetimes into a property other databases hold as dates, and a view sorts and filters it correctly again.
The Notion path is unchanged unless the settings name a time property there
(#4739).

**Score:** 2

#### What makes this deploy extra special

A lifehub user with a vault Agenda sees timed events keep a plain date after the next sync, with the
start time beside it, so a `.base` view over Datum sorts and filters as it did before the datetimes
arrived. A settings file that names its own time property or time zone is honoured; one that names
neither gets `Tijd`.

**Score:** 3

#### Pull Request

agenda-sync writes Datum as a date and the start time in its own property

