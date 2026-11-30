## feat/4610-bwj-cut-ends-on-notes-page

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

Issue #4610, the three steps its parking comment left: the credential gate went to #4612, the
preparation close-out to #4609 (PR #4615).

### CREATE

- [x] `cut-release.ps1`: where `Get-BwjPagesConfig` answers and the worker seam does not, withhold the cleared-receipt and end on the owed page, naming the new skill
- [x] `dkj-repo-workflow-bwj`: new `publish-release-notes` script and skill (note gate, login check, build without `-Worker`, publish, verified URL), helpers in `page-publish-rules.ps1`
- [x] `prepare-release` runbook step 9 and the `cut-release` skill page name the one-line route
- [x] `check-script-contract.ps1`: a record's `AnsweredBy` seam settles it, and `Get-ReleasePageWorkerName` names `Get-BwjPagesConfig`
- [x] plugin mirrors synced

### TEST

- [x] `bwj-page-publish.tests.ps1` (237 pass), `cut-release-guardrail.tests.ps1` (134 pass), `script-contract.tests.ps1` (455 pass), `check-plugin-integrity.ps1` (0 errors)

### DEPLOY: feat/4610-bwj-cut-ends-on-notes-page

A cut that drafts a release note, in a repo that answers `Get-BwjPagesConfig`, no longer prints the
"session can be cleared" receipt. It ends on *"The release-notes page is still OWED"* and names the new
`dkj-repo-workflow-bwj` skill `publish-release-notes`. That skill checks that the note commit
`release: vX.Y.Z release notes` exists after the tag and is pushed, that the tree is clean and
that the publish login works, builds the page without
`-Worker`, publishes it through `publish-page -Kind notes`, and leads its close-out with the verified
URL. Any other ending says the page is still owed and prints the command that finishes it. The
script-contract check takes a new optional record field, `AnsweredBy`. `Get-ReleasePageWorkerName`
names `Get-BwjPagesConfig` there, so a BWJ store is no longer told the worker seam is unanswered.

**Score:** 3

#### What makes this deploy extra special

For the owner of a BWJ store: a release day now ends on the release-notes link to share with
colleagues, published and checked, instead of four manual steps after a receipt that already said
"cleared". The session check also stops listing `Get-ReleasePageWorkerName` as an open question in
a store.

**Score:** 4

#### Pull Request

BWJ store cut session ends on the published release-notes page

