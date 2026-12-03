## fix/4790-refresh-suite-durations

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

#4790 proposed splitting `guard-live-theme.tests.ps1` (465 s) and `script-contract.tests.ps1` (429 s).
Those numbers came from `scripts/tests/suite-durations.json`, recorded on 2026-11-23 from runs that
predate #4437, which split both suites the same day. So the split has already landed. Measured on
three current PR runs (47120846854, 47118136186, 47115951631; `measure-suites`), the heaviest single
suite is now 322 s, and the pool comes to 10,459 s over 6 x 4 lanes, about 436 s per lane. The pool sets
the floor, not a single file. What still stands from the issue is its refresh step: the hint file held
209 suites against 226 today, with no row for either half. So every suite missing from it was charged the
stale 465 s maximum.

### CREATE

- [x] Re-recorded `scripts/tests/suite-durations.json` with `record-suite-durations.ps1` from the three runs above (226 rows; max now 322.1 s).
- [~] Splitting the two suites further: dropped, already done in #4437, and neither half is the floor any more.

### TEST

- [x] The gate reads the file only as a packing hint (its own note), so the suites under `ship-pr` prove it still parses.

### DEPLOY: fix/4790-refresh-suite-durations

The per-suite CI duration hints that pack the test shards are re-recorded from current CI runs. The
old file predated the split of the two heaviest suites (#4437), so it lacked 17 suites and charged each of
them a 465 s maximum that no suite reaches any more.

**Score:** 2

#### What makes this deploy extra special

Nothing reaches a consumer: the durations file packs this repo's own CI shards.

**Score:** N/A

#### Pull Request

suite-durations.json predates the #4437 split: refresh it from current CI runs

