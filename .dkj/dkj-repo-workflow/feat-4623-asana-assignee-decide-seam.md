## feat/4623-asana-assignee-decide-seam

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

#### The decision

#4623, option (2) as decided on the issue: make an unanswered `Get-AsanaDefaultAssignee` loud rather
than give it a BWJ-wide default, so no person's Asana ID enters this public repo. Item 3 of the issue
(report-issue names an unassigned task) already shipped in #4627.

### CREATE

- [x] Contract record `Get-AsanaDefaultAssignee` (`Adopt = 'decide'`, optional) in `script-contract-lib.ps1`, plugin copy and root mirror identical
- [x] New record field `AppliesWhen`, the inverse of `AnsweredBy`: `check-script-contract` judges the record only where the lib defines the named function (`Get-AsanaWorkspaceGid`, placed in every BWJ store and nowhere else), and skips it silently elsewhere
- [x] `build-config-blueprint` skips `AppliesWhen` records, so the generic blueprint asks no non-BWJ consumer about Asana (regenerated: unchanged, 50 records)
- [x] `adopt-dkj-repo-workflow-bwj` proposes a placeholder for the assignee and asks the owner for it, instead of placing `$null`; the extension README follows

### TEST

- [x] `script-contract.tests.ps1`: record count 50 to 51, plus asserts that the seam is silent without `Get-AsanaWorkspaceGid`, rolled into `[UNANSWERED]` with it, and answered by any definition including `{ $null }` (460 pass, 0 fail)
- [x] `config-blueprint.tests.ps1`: count compared against the contract minus `AppliesWhen` records, and the assignee absent from the blueprint (240 pass, 0 fail)
- [x] `shared-scripts.tests.ps1` mirror check green (1375 pass); changed `.ps1` files hold no non-ASCII byte

### DEPLOY: feat/4623-asana-assignee-decide-seam

The script-contract check gains a record that applies only where a named function is defined
(`AppliesWhen`, the inverse of `AnsweredBy`), and uses it for `Get-AsanaDefaultAssignee`: in a repo that
defines `Get-AsanaWorkspaceGid` and not the assignee, the session check now lists it under
`[UNANSWERED]`. Every other repo sees nothing new, and the generic config blueprint does not carry it.
`adopt-dkj-repo-workflow-bwj` asks for the assignee instead of placing `$null` (#4623).

**Score:** 2

#### What makes this deploy extra special

For a BWJ store maintainer: a store whose Asana tasks land on nobody is now told so at every session
start, until the store names an assignee or answers `$null` on purpose.

**Score:** 2

#### Pull Request

Make an unanswered Get-AsanaDefaultAssignee loud: a scoped 'decide' seam, and adopt asks for it

