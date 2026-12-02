## fix/4710-reviews-readiness-check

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

#4710's option 2, the one the issue says would have saved the measured pass on its own: the reviews pass
checks a branch before it records the approval. No new machinery: `check-branch-entry.ps1` already asks
the entry the questions `open-pr`'s entry gate asks, and it is read-only. Option 1 (a refusal in
`claim-issue -Park`) would not catch a label set by hand, which is exactly the measured case.

### CREATE

- [x] `github-issues-sweep-reviews` step 2 now checks the branch out, runs `check-branch-entry.ps1`, and
  reads the step list. An unfinished branch is held out before step 3 writes anything: one comment naming
  what is unfinished, the label off, so the sweep picks the issue up as `free`. Step 4 no longer checks
  out the branch a second time, and the close-out names the new hold-out reason. No step is renumbered,
  because `github-issues-sweep` cites this skill's step 4.

### TEST

- [x] Prose only, on a `disable-model-invocation` skill page; `ship-pr`'s gates cover the links and the
  shape. Confirmed `plugins/dkj-repo-workflow/scripts/lint/check-branch-entry.ps1` exists at the path the
  page names, and that the scaffold placeholder it quotes is the one `new-branch` writes.

### DEPLOY: fix/4710-reviews-readiness-check

`github-issues-sweep-reviews` step 2 runs `check-branch-entry.ps1` and reads the step list on each
branch before step 3 records the approval
([#4710](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4710)).

**Score:** 2

#### What makes this deploy extra special

`/github-issues-sweep-reviews` no longer approves a branch that cannot ship. Where an issue carries
`awaiting-review-dev` but its branch still has open steps or an unwritten changelog entry (a label set
by hand, for instance), the pass holds it out before recording any approval. It names what is
unfinished, takes the label off, and the next `github-issues-sweep` picks the issue up and finishes it.
Before, the owner's run recorded the approval anyway and then hit a refused ship.

**Score:** 2

#### Pull Request

github-issues-sweep-reviews checks a branch is shippable before it records the approval

