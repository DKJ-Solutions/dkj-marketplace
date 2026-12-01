## docs/4670-store-grouping-subfolders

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

#### Scope

Inbound #4670: generalise #4663 (year folders for log stores) into a grouping any store may declare in
the consumer's settings, read every store recursively one level deep, and widen the #4638 confinement
to the store's direct subfolders. Full chain, not the small-change lane: it touches ten skills.

### CREATE

- [x] `specialist-04-03-manual.md`: the #4663 bullet became *A store may declare a grouping, and every read of a store is recursive, one level deep* (select field, date year or derived field; log stores default to year; moves keep path-carrying wikilinks); the confinement bullet takes a grouping subfolder, one level deep, its name built under the file-name rule.
- [x] `agenda-sync/settings-lookup.md`: a section on naming a store's grouping; `vault-schema.md` says grouping subfolder.
- [x] `agenda-sync`, `agenda`, `inbox-sweep`, `inbox-sync`, `tasks-to-dossier`, `task-phases`, `notion-issues-sweep`, `ai-radar`, `dossier-wordcount`: every vault read covers the folder and its direct subfolders, and new rows go in their grouping subfolder, each pointing at the manual rule.

### TEST

- [x] Skill and manual text only; the gates `ship-pr` runs judge it.

### DEPLOY: docs/4670-store-grouping-subfolders

Ian's manual now lets a life hub's settings name a grouping per store (a select field, the year of a date field, or a derived field such as a dossier's root area), with log stores grouping by year as before (#4663). Every vault writer (`agenda-sync`, `agenda`, `inbox-sweep`, `inbox-sync`, `tasks-to-dossier`, `task-phases`, `notion-issues-sweep`, `ai-radar`, `dossier-wordcount`) reads a store recursively one level deep, so a dedup no longer misses a row moved into a subfolder, and the folder confinement (#4638) admits a direct subfolder whose name passes the file-name rule (#4670).

**Score:** 2

#### What makes this deploy extra special

A life hub on a markdown vault can move its Agenda, Tasks and Dossiers rows into subfolders without the next unattended sync missing them and writing duplicates; before, a flat read made that move unsafe.

**Score:** 3

#### Pull Request

Vault writers read every store recursively and write into a consumer-declared grouping subfolder
