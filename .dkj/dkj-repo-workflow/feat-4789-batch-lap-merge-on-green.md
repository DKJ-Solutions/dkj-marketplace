## feat/4789-batch-lap-merge-on-green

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

The owner decided on #4789 to build the batch lap as proposed, falling back to today's one-at-a-time lap
when the batch run is red. Design: the batch is a chain of `batch: #N` merges on the trunk tip, pushed to
`merge-batch/<run>`; a member is covered when the merge it is about to make produces the batch's prefix
tree (changelog and branch documents aside), so no ref, subject or ordering is trusted.

**What it does not certify, for the owner to know:** CI runs the whole batch, not each prefix. A member before
the last lands a tree (the trunk plus members 1..k) that only the full batch was run on -- if a later member
then drops out, the trunk sits on such a tree until the next CI run on `main`. That is how every batching
merge queue works, GitHub's included; the last member's merge reproduces the tested tree exactly.

Reviewed by Victor #19 and Sebastian #23; their fixes are in (chain built with `merge-tree`/`commit-tree` and the
PAT held for the push alone, `.github/` changes kept out of a batch, strict status letters, check runs read per
name and from GitHub Actions only, an unregistered batch run aged out after 10 minutes, and the next-sweep wake
written only after a confirmed merge). Filed: #4799 (consumer template), #4800 (`--match-head-commit`).

### CREATE

- [x] `scripts/lib/merge-batch-lib.ps1` (mirrored): the certificate, the check-state read, the candidate list
- [x] `scripts/ci/build-merge-batch.ps1` and the `batch` job in `merge-on-green.yml`; `ci.yml` runs on `merge-batch/**`
- [x] `ship-pr.ps1` step 3b reads, and waits for, the batch certificate before the docs discount and the lap
- [x] `get-merge-suite-skip.ps1` skips the suites when the merged tree is a green batch tip's tree
- [x] a batched merge wakes the next sweep at once (`Get-MergeBatchWakeVerdict`), only after the merge read back MERGED

### TEST

- [x] `merge-batch-lib.tests.ps1`: pure functions, and real git for a green batch landing in order, a member
  pushed again mid-run, a non-member commit on the trunk, and a batch commit carrying more than its merge
- [x] `merge-on-green-lib.tests.ps1`, `ci-shard.tests.ps1`, `ship-pr-trusted-root.tests.ps1` and the four gates green
- [x] the workflow half is proved only by its first live sweep after the merge (workflow_run runs the trunk's copy)

### DEPLOY: feat/4789-batch-lap-merge-on-green

The merge-on-green sweep gains a batch lap. When two or more armed pull requests are eligible at once, it
merges them all onto `main` as one `merge-batch/<run>` branch, which CI certifies in one run. `ship-pr`'s
step 3b accepts that run for each member whose merge produces the batch's prefix tree (the changelog and
branch documents aside), and waits for it while it is still running, instead of a forward lap per pull
request. The merge-commit certificate (#2303) skips the suites when the merged tree is a green batch's
tree, and a batched merge wakes the next sweep at once. A red batch certifies nothing, and every member
laps one at a time as before.

**Score:** 3

#### What makes this deploy extra special

A burst of pull requests that go green together no longer merges one CI cycle apart: on December 3, 2026
ten took two and a half hours, where a batch takes one CI run plus a short sweep per member. For now this
reaches the source repo's own sweep only; a consumer's merge-on-green template is unchanged.

**Score:** 3

#### Pull Request

merge-on-green: a batch lap certifies armed PRs that go green together in one CI cycle

