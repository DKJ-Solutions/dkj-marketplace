## feat/4566-hub-issues-filing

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

The life hub team gets one shared block (`subagent-shared/hub-issues-tracker.md`) generated into all
six of its agent defs, rather than the rule copied into three manuals: one source, and every specialist
that writes into the hub reads it. The hub's settings or lens name where its Issues database lives and
what its properties are called; the plugin names no IDs and no property names.

### CREATE

- [x] `plugins/dkj-subagents/subagent-shared/hub-issues-tracker.md`: where a hub's settings name an
  Issues database, a finding about the hub is filed there under the ordinary filing rules; a row is
  about the machine or the structure, never an owner's to-do; closing takes a status, a reason and a date.
- [x] Sentinels added under `findings-become-issues` in the six `dkj-subagents-lifehub` agent defs and
  filled by `build-agent-defs.ps1`.
- [x] The teams README's list of shared blocks names the new one (twenty).

### TEST

- [x] `build-agent-defs.ps1` updated all six defs; the integrity gate's drift check runs in `ship-pr`.

### DEPLOY: feat/4566-hub-issues-filing

The six life hub specialists now carry a shared block, `hub-issues-tracker`, saying that a hub keeping
its own Issues database is the tracker for findings about the hub itself: filed without asking,
searched first, one problem per row, closed with a status, a reason and a date. A finding about the
repo, a script or a skill keeps the repo's tracker.

**Score:** 2

#### What makes this deploy extra special

A life hub whose settings name an Issues database (in Notion, say) gets its findings filed there by the
specialists rather than left in a reply or a review page. The hub names the database and its property
names in its own settings; a hub that names none keeps working as before.

**Score:** 3

#### Pull Request

Life hub specialists file findings in the hub's Issues database

