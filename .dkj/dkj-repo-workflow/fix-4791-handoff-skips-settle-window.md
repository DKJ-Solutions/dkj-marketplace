## fix/4791-handoff-skips-settle-window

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

#4791 measured 12.9-14.8 min between green and merge on every PR the merge-on-green sweep finished. That is
the 10-minute settle window plus the sweep's own run. The issue's open question was why no live ship merged
them. The answer is in the tree: since #4355 an issue sweep ships with `-HandOff`, which exits right after
arming, so for those PRs there is no live ship to race, by design. The window guards against a race that
cannot happen there.

Repair: the hand-off exit writes a second label, `merge-on-green-handoff`. The picker reads it as "no live
ship holds this" and drops the window to 0, while every other check stays fail-closed. A live `ship-pr` that
arms the PR again lifts the label, so the window returns whenever a session is watching.

### CREATE

- [x] `merge-on-green-lib.ps1`: `Get-MergeOnGreenHandOffLabel`; `Test-MergeOnGreenRequiredChecksSettled -HandedOff`; the PR and stranded verdicts pass it
- [x] `ship-pr.ps1`: `Set-ShipMergeOnGreenHandOff`; the hand-off exit sets the label; arming lifts it, blind too where the payload could not be read (review)
- [x] `ship-pr` skill page: the `-HandOff` row names the label
- [x] Mirrors regenerated (`build-shared-scripts.ps1`)

### TEST

- [x] `merge-on-green-lib.tests.ps1`: the hand-off section (window 0, still fail-closed, exact-case label, arm label still required, ship-pr source shape, lift before write): 435 pass, 0 fail
- [~] The full gate: not a step run here; `ship-pr` runs it at the ship and records the result in the PR

### DEPLOY: fix/4791-handoff-skips-settle-window

A pull request shipped with `ship-pr -HandOff` now carries a second label, `merge-on-green-handoff`, and
the merge-on-green sweep merges it as soon as its required checks are green, instead of waiting out the
10-minute settle window first. That window exists to avoid racing a live `ship-pr`, and a hand-off has none
(#4791 measured 12.9-14.8 min from green to merge on every swept PR). Every other refusal still holds, and a
live `ship-pr` that arms the PR again lifts the label, so the window comes back when a session is watching.

**Score:** 3

#### What makes this deploy extra special

A maintainer who runs an issue sweep sees each handed-off pull request land about ten minutes sooner.

**Score:** 2

#### Pull Request

A handed-off PR skips the merge-on-green settle window

