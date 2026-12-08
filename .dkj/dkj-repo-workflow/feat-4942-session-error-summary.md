## feat/4942-session-error-summary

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

#### The decision being built

#4942, decided by the owner on December 8, 2026 (option 1): the session checks add a one-line
`systemMessage` summary of their `[ERROR]` count that the person sees, covering every session-check
ERROR. Option 3 (moving the Asana pin automatically) stays with #4941.

### CREATE

- [x] `sessioncheck-summary.ps1`: a function counting `[ERROR]` lines plus a stdin wrapper that emits SessionStart JSON. Four byte-identical copies, one per plugin whose hook uses it (dkj-repo-workflow, -bwj, developers, shopify).
- [x] `sessioncheck-dispatch.ps1` adds the count over all its checks' output to its systemMessage, and its docstring names the new line.
- [x] The three standalone checks (closed-message, roster, shopify-floor) pipe through their plugin's copy in `hooks.json`, and each docstring says why.

### TEST

- [x] `sessioncheck-dispatch.tests.ps1` (98 asserts) covers: the dispatcher with and without `[ERROR]` lines and alongside release-freshness's own systemMessage; the wrapper on blank stdin, without ERROR, with ERROR and passing JSON through; ASCII purity; the identical copies; and the three hooks.json wirings.
- [x] `hook-stdin-guard.tests.ps1` (73) and `hook-fail-closed.tests.ps1` (52) pass with the new hook file in place.

### DEPLOY: feat/4942-session-error-summary

Session checks now show the person a one-line count of their `[ERROR]` findings
([#4942](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4942)). Until now those lines reached
only the model's session context, so a stale Asana workflow pin was reported at every session start
and still went unseen. The full report stays in the session context. The new line appears only when
there is at least one error, and it comes from the workflow dispatcher and from each standalone
check: the bwj closed-message check, the developers' roster check and the shopify floor check.

**Score:** 3

#### What makes this deploy extra special

A maintainer running these plugins sees, at session start, that a check found something to act on,
without having to ask the session.

**Score:** 3

#### Pull Request

Session checks show the person a one-line [ERROR] summary
