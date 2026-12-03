## fix/4800-merge-match-head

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

- [x] Verify #4800 against the tree: the step-4 `gh pr merge` call names no head, and a `pull_request` run's `head_sha` is the PR head (run 47128988283: equal to PR #4796's `headRefOid`). #4789's batch certificate is not on `main`, so the pin is to the certifying run's head.

### CREATE

- [x] Step 3b reads `head_sha` beside `created_at` from each certifying run; `Get-CertifiedHeadSha` (pr-issues-lib, both copies) reduces them to one full SHA or nothing; step 4 adds `--match-head-commit` with it and names the pin in a refused merge.

### TEST

- [x] `pr-issues.tests.ps1` green (1238 asserts): nine for `Get-CertifiedHeadSha`, four pinning the step-3b read, the step-4 pin and the no-single-head refusal.
- [x] Victor and Sebastian reviewed the diff: no bugs; both flagged the unpinned fall-through on disagreeing runs, now a refusal.

### DEPLOY: fix/4800-merge-match-head

`ship-pr` now pins its merge to the head the certifying CI run tested (`gh pr merge --match-head-commit`). A push to the branch after step 3b's staleness reading makes GitHub refuse the merge instead of merging a head that reading never covered; the refusal says so, and a re-run certifies the new head. Certifying runs that do not name one head (they disagree, or a `head_sha` does not read) refuse the merge rather than ship it unpinned. Where step 3b read no run (`-SkipStaleCheck`, no required check) the merge stays unpinned, as before, and the run says so. This prevents a failure that has not happened yet: an uncertified head merged in the seconds, or the forward lap, between the certificate and the merge.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

ship-pr pins the merge to the certified head

