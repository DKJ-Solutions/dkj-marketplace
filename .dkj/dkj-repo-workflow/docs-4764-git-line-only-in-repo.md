## docs/4764-git-line-only-in-repo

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

Inbound #4764. Verified on pickup: both subagent defs already carry the store-aware clause the issue
asks for (#4139), so that half is stale. What stands: Ian's and Onyx's manuals tell them to run
`git status` + `git branch` although both have Bash and PowerShell disallowed, Onyx's manual has no
out-of-repo clause, and both subagents say "you work on the branch" unconditionally.

### CREATE

- [x] Ian's and Onyx's manuals: the branch rule applies only where the brain lives in the repo, the
  main thread runs the git check, and an out-of-repo store has no branch
- [x] Both subagent defs: "work on the branch" scoped to a brain in the repo

### TEST

- [x] Security review (Sebastian) and copy edit (Edith) of the diff
- [~] No suite covers manual prose; ship-pr's gate runs the integrity checks

### DEPLOY: docs/4764-git-line-only-in-repo

Ian and Onyx no longer carry a `git status` + `git branch` step they cannot run: the branch rule now
applies only where the brain lives in the repo, the main thread runs the check before deploying them, and
a vault or Notion store has no branch
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[`specialist-04-04-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-04-manual.md), #4764).

**Score:** 1 -- it prevents Ian or Onyx stalling on a git step their tools refuse, or looking for a
branch on a store outside the repo.

#### What makes this deploy extra special

A lifehub user whose hub lives in a vault or Notion no longer sees Ian or Onyx ask about a branch.

**Score:** 1

#### Pull Request

Ian and Onyx: the branch check applies only where the brain lives in the repo

