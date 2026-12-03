## docs/4774-shorten-skill-descriptions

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

Decision on #4774 (DaveKJohn, 2026-12-03): a shortening sweep, ceiling basis unchanged, no skill moved to
`disable-model-invocation`. The twelve model-invocable descriptions at 200-250 characters go to about 150.
`task-phases` and `dossier-wordcount` are left out: open PR #4775 already shortens both, and touching them
here would conflict.

### CREATE

- [x] Eleven descriptions shortened to 139-155 characters, trigger phrases kept: `asana-dave-todo-sweep`,
  `publish-release-notes`, `asana-dave-inprogress-sweep`, `notify-live`, `accept-notebook`, `inbox-sync`,
  `obsidian-issues-sweep`, `tasks-to-dossier`, `ai-radar`, `log-mental-block`, `move-data-to-cloud`

### TEST

- [x] Measured with `measure-skill-lib.ps1`'s own readers: the sum went from 9,909 to 9,116 of 10,000
- [x] Every detail dropped from a description (unattended runs, Gmail read-only, `-LiveSince`, the
  fallback) is still stated in that skill's body
- [x] No test or doc outside the skills quotes an old description (grep)

### DEPLOY: docs/4774-shorten-skill-descriptions

Eleven of the longest model-invocable skill descriptions are shortened to about 150 characters each, so
check 48's sum drops from ~9,910 to ~9,120 of its 10,000 ceiling and the next new skill fits without
trimming somebody else's (#4774).

**Score:** 2 -- it frees about 790 characters of the listing budget, which was full enough that every new
skill had to shorten another one in its own branch.

#### What makes this deploy extra special

N/A -- each skill still triggers on the same phrases; only its one-line listing text is shorter.

**Score:** N/A

#### Pull Request

Shorten the longest model-invocable skill descriptions to free the listing budget
