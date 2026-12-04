## fix/4831-project-gid-follows-variable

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

The home-board rule of #4282 reads the repo's board GID from the text of Get-AsanaProjectGid; where that function returns a variable, the read came back empty and a multi-board card was never moved. The reader now follows return $script:X / $X to the variable's literal assignment in the same file.

### CREATE

- [x] `Get-RepoProjectGid` (both copies: `asana-closed-message.ps1` and `asana-open-section.ps1`, held equal by the parity assert) follows a `return $script:<Name>` / `$<Name>` in `Get-AsanaProjectGid` to that variable's literal assignment in the same file; two assignments naming different GIDs read as none (fails closed).

### TEST

- [x] Four new asserts in `dkj-repo-workflow-bwj.tests.ps1`: smartwatchbanden's measured shape (`$script:AsanaProjectGid = '...'` plus `return $script:AsanaProjectGid`) with a commented-out decoy, a bare variable, two conflicting assignments, an unassigned variable. Suite green: 1158 asserts.

### DEPLOY: fix/4831-project-gid-follows-variable

The #4282 home-board rule now also fires where a repo's `Get-AsanaProjectGid` returns a variable instead of a literal GID: `asana-closed-message` moves a card that is on several boards to InReview (and back to InDevelopment on a reopen) on the repo's own board, and `asana-open-section` keeps it in step, where both skipped the move before ([#4831](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4831)).

**Score:** 2

#### What makes this deploy extra special

A store repo whose config sets the board GID in a script variable gets its multi-board Asana cards moved again, so a requester who also keeps the task on a team board sees the card follow the message.

**Score:** 2

#### Pull Request

Get-RepoProjectGid follows a returned variable to its literal

