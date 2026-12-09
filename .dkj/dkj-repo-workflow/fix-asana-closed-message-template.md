## fix/asana-closed-message-template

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

The session check reports the workflow differs from the template: it is still pinned to c9fa022 from #4665 and lacks the ISSUE_ASSIGNEES line from #4664. Take the template verbatim, pinned to v8.10.0's commit.

### CREATE

- [x] Copy `templates/asana-closed-message.yml` over `.github/workflows/asana-closed-message.yml` verbatim, with `@@SCRIPTS_REF@@` replaced by v8.10.0's commit `9b2fc79` (the `^{}` line of `git ls-remote`).

### TEST

- [x] A `diff` against the template now shows only the `ref:` line, the one line the adopt skill tells a copy to change.

### DEPLOY: fix/asana-closed-message-template

This repo's own `asana-closed-message` workflow was still pinned to `c9fa022`, the pre-v8.0.0 commit #4665 took ahead of a release, and it lacked the `ISSUE_ASSIGNEES` line from #4664. So the Asana task of a closed `bwj` issue got the older message, which credits only the token owner, and the session check reported an `[ERROR]` at every start. It now matches the v8.10.0 template, pinned to that release's commit.

**Score:** 2

#### What makes this deploy extra special

N/A: this is the workflow file of this repo alone, and no consumer takes it.

**Score:** N/A

#### Pull Request

Bring asana-closed-message.yml back to the v8.10.0 template

