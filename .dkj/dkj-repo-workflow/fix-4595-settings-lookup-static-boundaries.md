## fix/4595-settings-lookup-static-boundaries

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

Rewrite the Boundaries bullet in `agenda-sync/settings-lookup.md` so it names no per-skill vault status.
All blockers (#4591, #4592, #4593, #4597) have merged; the line on the trunk still read #4585 and #4586
as pending although both had landed.

### CREATE

- [x] Replace the per-skill enumeration with a static sentence: each skill's own step says which store it writes to.
- [x] Grep the plugins for another copy of the enumeration (none found).

### TEST

- [x] Copy read (Edith): the bullet reads as one sentence pair, cites #4595, and keeps the stop-line rule.

### DEPLOY: fix/4595-settings-lookup-static-boundaries

The lifehub `settings-lookup` page no longer lists which skills already write to a markdown vault
(#4595). That list went stale twice as the sibling vault branches landed and collided on the same
line; the page now says each skill's own step names its store.

**Score:** 1

#### What makes this deploy extra special

Prevents the next skill that moves to a vault from conflicting with every other branch on one shared line.

**Score:** 1

#### Pull Request

settings-lookup Boundaries line stops enumerating per-skill vault status

