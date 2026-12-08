## feat/4958-flat-quest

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

Issue #4958 (feature-inbound): teach Quinn the flat-layout quest variant beside the book/chapter
model. The issue proposes picking the variant by "whether the hub's stores declare books". The tree
already has a declared switch for that, `hub shape: flat` (#4947), which must never be inferred from
the folders. So the variant hangs on that declaration and does not add a second test.

### CREATE

- [x] Quinn's manual: a flat-variant bullet under the three container-tree quest bullets (story with
  a route, goals are task cards via `Dossier`, order is the story's `Tasks` list, "Done when:" plus
  `Objectives`, done when every goal is logged, no game fields, reward is the hub's choice).
- [x] Quinn's agent def, step 2: the one-line pointer to the flat variant.
- [x] Ian's manual, the flat-shape paragraph: how a quest is placed there.

### TEST

- [x] Read back: the task-phases and inbox-sync skills already drop `Quest`, `Book` and `Order` under the
  flat shape, and task-phases step 3 still lists a recurring copy on its dossier's `Tasks` list. That
  is the route order, so no skill needs a change.

### DEPLOY: feat/4958-flat-quest

In a life hub that declares the flat shape, Quinn now designs a quest as a story whose goals are task
cards linked through `Dossier` ([#4958](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4958)).
The route runs in the order of the story's `Tasks` list, and each goal opens with "Done when:" and keeps
its 15-30 minute steps under `Objectives`. No XP or other game fields are added. Ian's manual places a
quest that way. Hubs on the container tree keep the book/chapter model.

**Score:** 2

#### What makes this deploy extra special

The owner of a flat hub can ask Quinn for a quest again without being given books, chapters and XP
fields their vault has no place for.

**Score:** 3

#### Pull Request

Quinn: a quest in a flat vault is a story whose goals are tasks linked through Dossier

