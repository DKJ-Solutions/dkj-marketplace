## fix/5001-pin-branch-without-pr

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

Issue #5001: step 2b of `update-plugins.ps1` (#4941) skipped any existing `fix/asana-scripts-pin-X-Y-Z`
branch with "an earlier run's PR for this pin is likely still open". Measured on December 9, 2026, that
branch had no PR at all: an earlier run committed the pin move and stopped before `ship-pr`, and every
later run skipped it under a `0 failed` receipt. The repair asks GitHub before choosing the line, as
the issue proposes. Why the first run stopped is still inferred, so it is not part of this branch.

### CREATE

- [x] `scripts/task/update-plugins.ps1` and its plugin mirror: an existing pin branch is checked with
  `gh pr list --head <branch> --state all`. An open PR keeps the skip and names the PR. No PR, or one
  closed unmerged, is a `failed` outcome that names how to finish the branch. A merged PR whose pin
  still reads behind is also `failed`. When GitHub cannot be asked, the step skips with the reason.
- [x] `scripts/tests/update-plugins.tests.ps1`: a `gh.cmd` double, with cases 35 (open PR), 35b (no PR),
  35c (closed PR) and 35d (gh unreadable).
- [x] `scripts/tests/native-capture.tests.ps1`: the bounded-capture count moved 141 -> 142 for the new
  `$prRead`, audited in its comment.

### TEST

- [x] `update-plugins.tests.ps1`: 237 pass, 0 fail. `native-capture.tests.ps1`: 360 pass, 0 fail.

### DEPLOY: fix/5001-pin-branch-without-pr

`update-plugins` step 2b no longer assumes that an existing Asana scripts-pin branch has an open PR. It
asks GitHub first (#5001). An open PR is still skipped, now by number. A branch with no PR, or with a
PR closed unmerged, now fails the run and names how to finish it, where it used to be skipped as
"likely still open" while the pin stayed behind under a clean receipt.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose earlier `update-plugins` run stopped halfway is now told to finish the pin
branch, rather than having the pin silently stay a release behind.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch without a PR is reported as parked, not in flight

