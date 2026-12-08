## docs/4953-endpoint-folder-view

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

Carry the endpoint-folder rule of #4953 in the information architect's manual, inside the flat,
question-driven shape (#4947, #4949). The checker follow-up the issue names as possible is #4955.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`), flat-shape bullet: an endpoint folder (decision
  question *None*) shows the shared `.base`'s view named after it on its folder note, no `##` per note,
  and is collapsed in the explorer by one CSS snippet that gains the folder in the same turn as its view.

### TEST

- [x] Docs only: no script or skill reads this text. `ship-pr`'s gate runs the manual checks.

### DEPLOY: docs/4953-endpoint-folder-view

In a life hub with the flat, question-driven shape, the information architect now shows an endpoint
folder (one whose decision question is *None*) as a Bases view on its folder note, named after the
folder, and keeps it collapsed in Obsidian's file explorer through one CSS snippet listing the endpoint
paths ([#4953](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4953)). A folder of ~90 or ~500
notes stays readable without subfolders, and no file moves, so no link breaks.

**Score:** 2

#### What makes this deploy extra special

A hub owner on the flat shape sees a long endpoint folder as one table instead of a buried explorer
list; a hub on the default container tree sees nothing change.

**Score:** 2

#### Pull Request

An endpoint folder shows its notes as a view on its folder note, collapsed in the explorer

