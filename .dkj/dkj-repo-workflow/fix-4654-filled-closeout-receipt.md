## fix/4654-filled-closeout-receipt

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

Inbound #4654: after `ship-pr`, a session wrote a 12-line close-out and dropped the clearance verdict,
with the template in front of it. The template's blanks invite composition, while the run already knows
every fact they ask for. Repair: `ship-pr` hands over the finished receipt line, and the verdict is one
of two fixed phrases. The issue's optional Stop hook already exists as `closeout-gate` (#2050), so it is
not rebuilt here.

### CREATE

- [x] `closeout-lib.ps1`: `Write-CloseOutReceipt` gains `-Done` (a filled line to copy, under a heading
  saying it is the whole close-out) and `-HoldReason`; new `Get-CloseOutVerdict` (the two fixed phrases)
  and `Get-ShipReceiptDone` (PR, outcome, `closes #n` from `-Resolves`).
- [x] `ship-pr.ps1`: all three endings (merged, `-HandOff` armed, merge queue) pass `-Done`; the queue
  ending passes a hold reason where nothing folds the entry.
- [x] Mirrors regenerated with `build-shared-scripts.ps1`.
- [x] Chris' manual: one paragraph on why the receipt is now filled in.

### TEST

- [x] `closeout-lib.tests.ps1`: filled receipt keeps three lines, exact copy line, no duplicate citation,
  hold verdict in both shapes, `Get-ShipReceiptDone` for all three outcomes, every ship-pr ending passes
  `-Done`. 133 pass, 0 fail locally; the full gate runs in `ship-pr`.

### DEPLOY: fix/4654-filled-closeout-receipt

`ship-pr` no longer prints a close-out template with blanks: it prints the finished receipt line, for
example `Shipped PR #83: merged and folded (closes #81). Session can be cleared.`, under a heading that
says to reply with that line and at most `Filed #<n>.`. The clearance verdict is one of two fixed
phrases, `Session can be cleared.` or `Do not clear: <reason>.` (the merge-queue ending says the latter
where nothing folds the entry). Built in `Write-CloseOutReceipt -Done/-HoldReason` with
`Get-ShipReceiptDone` and `Get-CloseOutVerdict` in `closeout-lib.ps1` (#4654).

**Score:** 2

#### What makes this deploy extra special

Whoever runs the workflow gets a close-out after every shipped PR that is one line naming the PR, the
issues it closed and whether the session can be cleared, instead of a summary they have to read to find
that answer.

**Score:** 3

#### Pull Request

ship-pr prints a filled-in close-out receipt with a fixed clearance verdict

