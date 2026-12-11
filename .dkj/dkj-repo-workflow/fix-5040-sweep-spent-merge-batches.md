## fix/5040-sweep-spent-merge-batches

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

Issue #5040: the age sweep of `merge-batch/*` branches lived only in `build-merge-batch.ps1`, which the
`batch` job runs only when the picker hands over a batch. Move the deleting to a job that runs on every
merge-on-green run, and define "spent" once.

### CREATE

- [x] `Test-MergeBatchExpired` (pure), `Get-MergeBatchTipEpoch` and a shared `Invoke-PushWithToken -Token` in `scripts/lib/merge-batch-lib.ps1` (and its plugin mirror)
- [x] New `scripts/ci/sweep-merge-batches.ps1` -- the one deleter, fail-quiet, `-NoPush` for a local look
- [x] `build-merge-batch.ps1` only skips a spent tip as not live; its help no longer claims it sweeps
- [x] `merge-on-green.yml`: new `sweep-batches` job with no `needs:` and no `if:`, from `trusted-main`, PAT for the delete alone; and the comment line above `batch:` that carried literal `\n` sequences split into real lines

### TEST

- [x] `merge-batch-lib.tests.ps1`: 8 expiry cases plus a real-git scenario (an old batch is deleted, a fresh one stays, `-NoPush` deletes nothing) -- 67 pass
- [x] `merge-on-green-lib.tests.ps1`: asserts on the `sweep-batches` job's shape -- 453 pass
- [x] `sweep-merge-batches.ps1 -NoPush` against the real origin: 0 standing (the two stale branches of the issue were already gone), exit 0

### DEPLOY: fix/5040-sweep-spent-merge-batches

Spent `merge-batch/*` branches are now deleted by a `sweep-batches` job that runs on every merge-on-green
run, instead of only when a batch is being built; they no longer stand on the remote for days.

**Score:** 2

#### What makes this deploy extra special

N/A -- the merge-batch lap runs only in this repo's own workflow; no consumer template carries it.

**Score:** N/A

#### Pull Request

Sweep spent merge-batch branches on every merge-on-green run

