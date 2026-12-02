## feat/4723-orchestrator-hub-issues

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

Inbound #4723: the hub-issues filing rule reached the six lifehub subagent defs only, so a main-thread
session (Chris acting as a lifehub specialist, or a developer specialist in the main loop) had no rule
sending a hub finding to the hub's Issues store. The generator writes shared blocks into agent defs and
personas only, not manuals, so the one place every main-thread route reads is the orchestrator persona,
which is always loaded. One clause on its existing filing rule, not a copy of the whole block: the
persona loads in every consumer, lifehub or not.

### CREATE

- [x] Orchestrator persona: the filing rule names the hub's Issues store as the tracker for a hub
      finding, pointing at the `hub-issues-tracker` block for the detail.

### TEST

- [x] Gates via ship-pr (plugin integrity, the persona checks, the suites).

### DEPLOY: feat/4723-orchestrator-hub-issues

The orchestrator persona now carries the life hub filing rule (#4723): in a hub whose settings name an
Issues store, a finding about the hub goes there, from the main thread too, and is cited by its number.
Until now only the six lifehub subagent definitions carried it.

**Score:** 2

#### What makes this deploy extra special

A life hub owner whose session works in the main thread now gets hub findings filed in the hub's
Issues store rather than left in a reply or sent to the repo tracker.

**Score:** 2

#### Pull Request

The orchestrator carries the hub-issues filing rule

