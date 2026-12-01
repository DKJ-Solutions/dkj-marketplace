## feat/4682-todo-sweep-on-hold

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

Issue #4682 (inbound): a Todo card whose intake says "a decision comes first" belongs in the
board's `On Hold` section, not in `2. In Progress`, because nobody works on it. `On Hold` has no
stage code, so the move script needs a route by name.

### CREATE

- [x] `asana-section-lib.ps1`: `Find-SectionGidByName` (exact, trimmed, case-insensitive; throws on
  none and several); `Invoke-AsanaTaskMove` takes `-Section` or `-SectionName`, exactly one.
  `Find-SectionGid` unchanged.
- [x] `move-asana-task.ps1` and its skill page: the `-SectionName` route, with an `On Hold` example.
- [x] `asana-dave-todo-sweep`: "a decision comes first" moves to `On Hold` (fallback `-Section 2`
  where the board has none, named in the close-out); step 4, the close-out and "What it never
  does" name `On Hold` as the third target.
- [x] `bwj-asana-move-task.tests.ps1`: 12 asserts for the name route.

### TEST

- [x] `bwj-asana-move-task.tests.ps1`: 51 pass, 0 fail; `dkj-repo-workflow-bwj.tests.ps1`: all
  asserts pass.

### DEPLOY: feat/4682-todo-sweep-on-hold

`asana-dave-todo-sweep` now moves a card whose intake says "a decision comes first" to the board's
`On Hold` section instead of `2. In Progress`, and `move-asana-task` can reach a section without a
stage code by name: `-SectionName 'On Hold'` (#4682).

**Score:** 3

#### What makes this deploy extra special

Whoever sweeps their Asana Todo column no longer has to move decision-first cards out of
`2. In Progress` by hand: they land in `On Hold`, where they wait for the answer.

**Score:** 3

#### Pull Request

asana-dave-todo-sweep moves 'a decision comes first' cards to On Hold

