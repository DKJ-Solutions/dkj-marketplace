## fix/4822-oversize-hash-number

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

Inbound #4822: `pr-issues-lib.ps1` cast every `#<n>` and `/issues/<n>` match with `[int]`, so a
12-digit Shopify theme id in a branch document threw and killed `open-pr`. Cause verified in the code
(four casts, in `Get-IssueMentions` and `Get-ClosedIssueNumbers`).

### CREATE

- [x] `scripts/lib/pr-issues-lib.ps1`: the four casts become `[int]::TryParse`, so a number too large
      to be an issue is skipped; the plugin mirror copied byte-identical.
- [x] `scripts/tests/pr-issues.tests.ps1`: three asserts (an oversize `#`-number, an oversize issue
      link, an oversize closing reference) beside a real issue number.

### TEST

- [x] `pr-issues.tests.ps1` standalone: all 1241 asserts pass.

### DEPLOY: fix/4822-oversize-hash-number

`open-pr` and `ship-pr` no longer die on a `#`-prefixed number too large to be an issue (a 12-digit Shopify theme id in a branch document): the issue-mention and closing-reference scans skip it instead of throwing an Int32 overflow ([#4822](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4822)).

**Score:** 2

#### What makes this deploy extra special

A store repo whose branch document cites a theme id ships without rewriting the id by hand first.

**Score:** 2

#### Pull Request

open-pr: a '#'-number above Int32 in the branch document no longer kills the run

