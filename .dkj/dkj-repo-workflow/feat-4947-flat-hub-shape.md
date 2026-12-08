## feat/4947-flat-hub-shape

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

#### Design

One opt-in setting, `hub shape: flat`, declared per skill in the hub's settings (absent = the container
tree, unchanged). Ian's manual carries one rule that describes the shape, names the container, book and
archive rules that stand aside under it, and states what replaces them. Each file-placing skill adds a short
"Under the flat shape" clause at the steps it changes. The issue's open point (where `someday-round` closes
a card) is not decided here: under the flat shape the round moves a card only into a `close folder` the
settings name, and otherwise leaves it and reports it.

### CREATE

- [x] Ian's manual: new rule *A hub may declare the flat, question-driven shape* (#4947).
- [x] `settings-lookup.md`: section *A hub's shape*.
- [x] `task-phases`: only files with the done-property are cards; properties only, never a move; yearly copy without book handling.
- [x] `tasks-to-dossier`: a finished task becomes a log note under the log folder, `Date` -> `Completed on`, no line on the story.
- [x] `agenda-sync`: two folders (birthday or not), an existing row found by Google ID anywhere under the plans folder and updated in place.
- [x] `inbox-sync`: placement by the folder notes' decision question and the test note; zero or two answers filed as a hub finding.
- [x] `someday-round`: close into a settings-named close folder; without one, the card stays and is reported.

### TEST

- [x] Read the whole diff against the issue's six shape points and its two details: each is covered, and every clause is conditional on the declared shape, so a hub without `hub shape` reads every skill as before.
- [x] The plugin-integrity and suite gates run in `ship-pr` (no pre-run, per the sweep rule).

### DEPLOY: feat/4947-flat-hub-shape

A life hub can now declare a second layout for its personal folder: flat leaf folders chosen by a decision
question, with no containers, books or archive folders (#4947). Ian's manual describes the shape and which
of its container and book rules stand aside under it. `task-phases`, `tasks-to-dossier`, `agenda-sync`,
`inbox-sync` and `someday-round` each say what they do there. In the flat layout a finished task becomes a
log note, and a phase run changes properties only. A hub that declares nothing keeps the container tree,
unchanged.

**Score:** 3

#### What makes this deploy extra special

The owner of a life hub laid out flat can now set `hub shape: flat` in their skill settings. The daily
task, calendar, inbox and someday runs then stop assuming containers, books and `_archief/`. Without this
they write chapters and archive moves into a hub that has none. A hub that declares nothing sees no
change.

**Score:** 3

#### Pull Request

Lifehub: support a flat, question-driven personal folder
