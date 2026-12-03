## feat/4740-agenda-sync-fold-same-title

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

Issue #4740 (feature-inbound): fold series with the same title, rule and calendar that differ only in
time of day into one Agenda row, the times as a list in the time property #4739 introduced, `Google ID`
as a list, matching on any id, and the fold named in the report.

### CREATE

- [x] `agenda-sync/SKILL.md`: the `Google ID` key may hold a list and matches on any id; step 1 folds
  same-title/same-rule/same-calendar series; step 2 merges rows made before the fold into one (the rest
  Vervallen, never deleted); step 3 drops one gone series from the lists; step 5 reports a fold.

### TEST

- [x] Doc-only change to a skill page; the lint and test gates run in `ship-pr` and CI.

### DEPLOY: feat/4740-agenda-sync-fold-same-title

`agenda-sync` now folds Google series with the same title, recurrence rule and calendar that differ only
in their time of day into **one** Agenda row: the start times as a list in the time property, the series
ids as a list in `Google ID`, matched on any of them, so a later run updates that one row. Rows made
before the fold are merged into one and the rest marked Vervallen, and the run's report names every fold
(#4740).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner who set up one habit as a series per hour sees a single row for it in the Agenda and the
quick switcher after the next sync, with every time on it, instead of N identical rows with suffixed file
names.

**Score:** 3

#### Pull Request

agenda-sync folds same-title series that differ only in time of day into one row

