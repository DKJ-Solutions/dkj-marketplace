## feat/4759-issues-sweep-waits-on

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

Inbound #4759: the hub issues sweep orders by size only, so a second machine can work an issue the
owner agreed must wait on another. Add an optional, settings-named waits-on property (vault: wikilinks;
Notion: a self-relation) that skips an issue while any issue it links is open.

### CREATE

- [x] `obsidian-issues-sweep` step 0: the optional waits-on property in the settings list
- [x] Step 2: the skip rule, the waiting line in the report, and a link to no issue not blocking
- [x] Step 5: `waiting on <numbers>` in the report table

### TEST

- [x] Security review (Sebastian) and copy edit (Edith) of the skill diff
- [~] No suite covers skill prose; ship-pr's gate runs the integrity checks

### DEPLOY: feat/4759-issues-sweep-waits-on

`obsidian-issues-sweep` honours a dependency between hub issues: where the settings name a waits-on
property, an issue linking another that is still open is skipped and reported as waiting, so a sweep on a
second machine no longer works it first
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep/SKILL.md), #4759).

**Score:** 2 -- an ordering between two issues was expressible only by holding one back by hand.

#### What makes this deploy extra special

A lifehub user can mark a hub issue as waiting on another by naming a waits-on property in the sweep's
settings; without it nothing changes.

**Score:** 2

#### Pull Request

obsidian-issues-sweep honours a waits-on property between issues

