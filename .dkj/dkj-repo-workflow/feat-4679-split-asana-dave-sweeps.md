## feat/4679-split-asana-dave-sweeps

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

Split `asana-dave-todo-sweep` in two at the owner's request (December 1, 2026, #4679): the Todo sweep triages and moves cards only, and a new `asana-dave-inprogress-sweep` builds the owner's `2. In Progress` cards whose issue is ready.

### CREATE

- [x] `asana-dave-todo-sweep/SKILL.md`: step 5 (the build) removed; the intake's readiness verdict now goes on the issue as a parking label at filing, which is what the build sweep reads
- [x] `asana-dave-inprogress-sweep/SKILL.md`, a procedure with no script of its own: the ready cards in `2.`, found through the issue's Asana link, built through `claim-issue`, `start-task` and `ship-pr` or parked for review
- [x] the extension README's skills table: the Todo row rewritten, the new row added

### TEST

- [x] `check-plugin-integrity.ps1`: both descriptions at or under 250 characters
- [x] Sebastian's security review, adopted: the build sweep builds only an issue the session account filed (ready is otherwise editable by anyone with write access), matches the marker exactly, takes no scope from others' comments, and counts every theme-file change as visible
- [x] Edith's copy edit, adopted: "not ready" in the Todo sweep's step 3 defined, no card "moved" by the build sweep, a note on the issue is not a message to the requester

### DEPLOY: feat/4679-split-asana-dave-sweeps

`asana-dave-todo-sweep` no longer builds: it triages the owner's `1. Todo` cards (intake, issue, card to `2. In Progress`) and parks an issue that is not ready at filing. The build moves to a new skill, `asana-dave-inprogress-sweep`, which takes the owner's cards in `2. In Progress` whose issue in the store repo is open, unparked and not held by somebody else, and builds them top to bottom: claimed, branched, then shipped or parked for the owner's eye.

**Score:** 3

#### What makes this deploy extra special

Triage and build are two commands now, so a pass over the whole Todo column is no longer held up by the build of its first ready card.

**Score:** 2

#### Pull Request

Split the Asana sweeps: Todo triages, In Progress builds

