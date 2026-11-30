## fix/4613-preview-sweep-before-push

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

Resolves #4613. The runbook's "sweep BEFORE the backup" asked for a sweep the live guard calls not spent:
before the push, this release's own previews are merged but not live. Make the two agree by narrowing the
before-push sweep, fail closed, and naming the way out where nothing else is left.

### CREATE

- [x] `Get-ThemeSweepPlan` takes `-NotYetLiveNames` and holds those previews with their own reason; new pure `Get-MergedBranchNamesFromSubjects` reads `merge: <branch>` and GitHub's merge-button subject (theme-lifecycle-rules.ps1, mirror synced)
- [x] `sweep-preview-themes -BeforePush`: a preview goes only when its branch is named merged at or before the last vX.Y.Z tag and not again since; a squash merge stays held; unreadable tags/history refuse `-Execute`; held previews name the way out (mirror synced)
- [x] Advice texts: `Get-ThemeSweepOrder` near/full messages (live-push-rules.ps1, both mirrors), `Get-ThemeSlotVerdict`'s full message, prepare-release runbook steps 0 and 5, THEME-LIFECYCLE-portable.md, the bwj CLAUDE.md line, the theme-lifecycle and live-preflight skill pages

### TEST

- [x] theme-lifecycle-rules.tests.ps1: held vs swept before the push, unchanged after it, living-branch order, both merge-subject shapes, squash not guessed, the script's fail-closed wiring
- [x] live-push-rules.tests.ps1 and dkj-repo-workflow-bwj.tests.ps1: the new advice wording is pinned

### DEPLOY: fix/4613-preview-sweep-before-push

The preview sweep that the runbook moves in front of the preflight at or near the theme limit now runs as
`sweep-preview-themes -BeforePush`, and takes only previews an earlier release already took live: a preview
goes only when the trunk's first-parent history names its branch merged at or before the last `vX.Y.Z` tag.
This release's own previews are held with their reason until the after-push sweep, which is unchanged. That
matches the live guard's definition of spent ("merged and, if pushed, already live"). A squash-merged
branch names none and stays held, and an unreadable tag list or history refuses `-Execute`. Where only this release's
previews remain, the run, the preflight and the runbook name the way out: free a slot by hand.

**Score:** 2

#### What makes this deploy extra special

A store at or near its theme limit no longer gets told to sweep previews the live guard then refuses to
delete: the runbook's step 0 now names a sweep that only takes an earlier release's leftovers, and says to
free a slot by hand when that is not enough.

**Score:** 3

#### Pull Request

The preview sweep before a live push removes only previews an earlier release already took live

