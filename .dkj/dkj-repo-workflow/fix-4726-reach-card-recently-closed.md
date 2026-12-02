## fix/4726-reach-card-recently-closed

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

Verified on pickup: finding 6's only read is `issue list --state open` in `Get-PullData`, so an issue
filed and closed inside one session (#4679) never reaches a session start while open. The open line stays
as it is; recently closed issues get a line of their own. Finding 6b stays open-only.

### CREATE

- [x] `closed-message-sessioncheck.ps1`: a fifth read, `recent` (closed in the last `$RecentClosedDays`
  = 14 days), and a second finding-6 line over it; a fixture without `recent` reads as empty
- [x] The search uses the range form `closed:<date>..*`, not `closed:>=<date>`: the suite's `gh.cmd`
  stand-in measured cmd.exe reading the `>` as a redirection and writing a file named after the date
  into the checkout, which any `.cmd` gh shim would do too
- [x] `README.md` of `dkj-repo-workflow-bwj`: finding 6 names recently closed issues

### TEST

- [x] `closed-message-sessioncheck.tests.ps1`: a recently closed labelled issue without a card is
  reported on its own line; one with a card (either marker form) or without the label is not; 96 passed,
  and no file leaks into the checkout
- [x] The full gate runs in `ship-pr`

### DEPLOY: fix/4726-reach-card-recently-closed

`closed-message-sessioncheck` now also reports a mirror-labelled issue with no Asana card when it was
closed in the last 14 days, on a line of its own. Until now finding 6 read open issues only, so an issue
filed and closed inside one session never had its missing card reported at any session start.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store repo, an issue that slipped past `report-issue` and was closed the same day now shows up
at the next session start, so the colleague who follows the label can still get a card.

**Score:** 2

#### Pull Request

closed-message-sessioncheck reports a missing Asana card on recently closed mirror-labelled issues too

