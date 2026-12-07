## docs/4890-folder-note-children-headings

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

- [x] Ian's manual (`specialist-04-03-manual.md`): a new rule that a folder note never repeats the table the page above shows for its folder, and lists its children as headings instead; the #4863 database folder note and the #4873 container of content now point at it instead of embedding a table.
- [x] The open exception (year folders with hundreds of rows) filed as a decision, #4892, and named in the rule.

### TEST

- [x] Read the three touched passages back together: no sentence still tells a folder note to embed the table its parent already shows. The gates run in ship-pr.

### DEPLOY: docs/4890-folder-note-children-headings

Ian's manual now forbids a folder note from repeating the table the page above already shows for its
folder ([#4890](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4890)). Under its h1 it lists
its children instead: one `##` heading per child in the folder's order, one line under each (its
`Subtitle`), `Children` naming the same, and a child whose `Parent` is inside the folder as `###`. A
database folder note under a bundling folder and a container of content follow it rather than embedding
a table. Year folders with hundreds of rows keep their table until the owner decides
([#4892](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4892)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who clicks one level deeper now gets the children listed as headings, instead of the
same table a second time.

**Score:** 2

#### Pull Request

Ian: a folder-note never repeats the parent's table; it lists children as headings

