## docs/4900-questline-is-a-book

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

### CREATE

- [x] Quinn's manual: a quest is a book in the hub's main dossier database and its assignments are the book's chapters (#4900); no separate quest note or count; a colliding field gets a prefix; game views live in the host `.base`; a finished quest archives like any story. The #4889 vocabulary (quest, assignment, objective) is kept; the old grouping label 'chapter' becomes 'stage', since chapter now names an assignment.
- [~] Ian's manual: dropped, it holds no quest placement text to change; filing a book's chapters is already covered by #4895.
- [~] Quinn's subagent def: out of this branch (agent-def review chain); its older vocabulary is filed as #4904.

### TEST

- [x] Searched the lifehub plugin for questline/chapter wording: the manual is consistent; Hugo's and Rutger's manuals only name Quinn's craft; the subagent def's mismatch is #4904.

### DEPLOY: docs/4900-questline-is-a-book

[Quinn](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-35-manual.md) now designs a quest as a book in the hub's own dossier database, with each assignment a chapter of that book in route order, instead of a quest database of its own (#4900). A finished quest goes to the archive like any finished story.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Quinn: a questline is a story's chapters, not its own database

