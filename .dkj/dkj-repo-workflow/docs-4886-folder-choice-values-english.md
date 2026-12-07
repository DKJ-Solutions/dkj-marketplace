## docs/4886-folder-choice-values-english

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

Inbound #4886: the #4847 rule (structure English, choice-list values in the hub's language)
contradicts itself for a field whose values are folders. Write the exception into Ian's manual.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`, the "Structural names in a vault are English"
  rule): a choice list whose values decide a page's subfolder holds English values, the whole list at
  once, and a rename of such a value moves folder, folder note, field values, schema choice list,
  `.base` views and filters, and skill layout settings in one move.

### TEST

- [x] Doc-only change: the manual's links and shape are judged by `ship-pr`'s gate.

### DEPLOY: docs/4886-folder-choice-values-english

Ian's manual now names the one exception to "choice-list values keep the hub's language": a field
whose values are folders (it decides the subfolder a page lives in) holds English values, for the
whole list, because each value is a container name and the two rules otherwise left a half-migrated
vault ([#4886](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4886)). Renaming such a value
moves the folder and folder note, the field on every page, the schema's choice list, every `.base`
view or filter and every skill layout setting that names it, in one move.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner whose vault splits a folder by a choice field (people by relationship, references by
domain, agenda by recurrence and month) now gets English folder values from Ian, and a rename that
moves everything at once instead of a half-migrated tree.

**Score:** 2

#### Pull Request

Ian's manual: a choice list whose values are folders is English

