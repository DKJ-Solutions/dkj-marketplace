## feat/5029-shelve-long-parks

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

- Owner's request (December 10, 2026): a park waiting more than 6 days is closed as not planned, label kept, to keep the open list readable.
- Defaults taken and reported: the age counts from the label event; only waits on another party shelve; a cleared wait reopens.

### CREATE

- [x] `claim-issue-lib.ps1`: `Get-ShelveLabels`, `Get-ShelveAfterDays`, `Get-LabelAddedAt`, `Get-ParkAgeDays`, `Format-ShelveComment`
- [x] `claim-issue.ps1 -Candidates`: the `shelve` verdict, and `reopen` for a shelved issue whose wait cleared
- [x] `github-issues-sweep` SKILL.md and candidates.md document both
- [x] mirrors rebuilt with `build-shared-scripts.ps1`

### TEST

- [x] `claim-issue.tests.ps1`: 16 new asserts, 816 passed
- [x] Victor + Sebastian review: a hand reopen restarts the clock, `reopen` only for a `Shelved:` issue, an unread wait is not shelved
- [x] live `-Candidates` run on this tracker: #4799, parked exactly 6 days, stays `skipped`

### DEPLOY: feat/5029-shelve-long-parks

A sweep's step 1 (`claim-issue.ps1 -Candidates`) now names a park that has waited on another party for
more than six days as `shelve`, with the line that closes it as not planned while keeping its
`awaiting-*` label, so a long wait no longer fills the open list. A shelved issue whose wait has cleared
reads `reopen`, judged exactly as an open park's `stale-park`
([`candidates.md`](../../plugins/dkj-repo-workflow/skills/github-issues-sweep/candidates.md#a-long-wait----shelve-and-reopen),
[#5029](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5029)).

**Score:** 2

#### What makes this deploy extra special

A repo owner running `github-issues-sweep` sees issues stuck on a client, an external event or another
repo leave the open list after six days, and come back by themselves when an answerable wait clears.

**Score:** 2

#### Pull Request

github-issues-sweep: shelve a park older than 6 days as not planned, and reopen it when the wait clears
