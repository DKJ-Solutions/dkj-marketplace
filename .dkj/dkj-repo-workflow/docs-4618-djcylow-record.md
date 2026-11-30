## docs/4618-djcylow-record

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

Step 4 of #4618, its last consumer (does not close it): the register follows djcylow-react, migrated from the
pre-7.0.0 and pre-8.0.0 ids in its own PR DaveKJohn/djcylow-react#191. No registered consumer carries the old
names any more, so step 5 is unblocked.

### CREATE

- [x] `consumers/djcylow-react.json`: `dkj-subagents-alpha` becomes `dkj-specialists-alpha`, and `dkj-repo-workflow-dkj` is registered, because the consumer enables it (it was the unregistered `dkj-solutions@` the record's notes named)

### TEST

- [x] The record parses as JSON; `check-consumers` reports it `[SKIP]` on this machine (its `localCheckout` is not at `../djcylow-react` here), as before this change
- [x] No record in `consumers/` names a `dkj-subagents-` id any more

### DEPLOY: docs/4618-djcylow-record

The consumer register names the new plugin ids for djcylow-react, the last consumer on the old names.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A
#### Pull Request

The djcylow-react record follows its migration to the v8.0.0 names (#4618 step 4)
