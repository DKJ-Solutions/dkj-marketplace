## docs/4910-bundling-folder-base-blocks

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

Inbound #4910: a folder that only bundles databases drops its own `.base` and shows each database through a `base` code block in its folder note.

### CREATE

- [x] Ian's manual (vault placement): the bundling-folder rule now prescribes one `base` code block per database with the same formulas and columns, no folder `.base`; a new database gets a new heading with its own block; the `Containers` table on the page above is a code block too. Database folders keep their own `.base`.

### TEST

- [x] Docs-only change; the gates run in ship-pr. Re-read the rule against the #4858 `Children` wording (a database folder's own folder note, or its `.base`), which still reads true.

### DEPLOY: docs/4910-bundling-folder-base-blocks

Lifehub: a folder that only bundles databases now shows each one through a `base` code block in its folder note, with the same formulas and columns in every block, and keeps no `.base` of its own; a new database under it gets a new heading with its own block, and the parent page's `Containers` table is a code block too. This replaces the container `.base` of #4863 in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4910).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner's file explorer loses the duplicate `.base` row beside each bundling folder note.

**Score:** 2

#### Pull Request

Bundling folder shows its databases through base code blocks

