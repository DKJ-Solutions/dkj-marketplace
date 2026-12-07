## docs/4896-logged-card-to-archive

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

- [x] tasks-to-dossier step 3.4: in a store placed beside its dossier, a logged card moves to `<Tasks folder>/<archive folder>/<year>/` through vault-move; the archive folder's name comes from the settings, never hard-coded (#4896, after #4802). A dossier folder left with only its folder note becomes a loose file (#4895). Settings list, hard limits and the container note updated to match.
- [x] Ian's manual, placement rule (#4839): a done row moves out of view once its target logs it.

### TEST

- [x] Read step 3 end to end for the container path (steps 1-3 skipped, step 4 still runs) and the no-archive-folder case (card stays): both consistent with the new move. The issue's `_archief` is the consumer's own name, so it is read from the settings rather than written here.

### DEPLOY: docs/4896-logged-card-to-archive

[`tasks-to-dossier`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/tasks-to-dossier/SKILL.md) now moves a finished card out of its dossier's folder once it has logged it, into the Tasks archive per year named in the hub's settings, so finished cards no longer pile up among the stories (#4896). [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) states the same rule.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

tasks-to-dossier: a logged card moves to the Tasks archive

