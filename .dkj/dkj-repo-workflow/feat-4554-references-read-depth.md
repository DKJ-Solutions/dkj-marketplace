## feat/4554-references-read-depth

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

Issue #4554: two rules for the references store, measured in a first live round of the behavioural
analyst. The hub template itself is #4556's subject, so this branch changes only the playbooks.

### CREATE

- [x] `knowledge-lookup` shared block: each source row records its read depth as its own field (full
  text, abstract, summary, not opened); regenerated into the eight agent defs that carry it.
- [x] Behavioural analyst (03-33) manual and subagent def: read depth on each source row, and an
  evidence floor for *established* (one linked source graded moderate or high, read beyond its abstract).
- [x] Placement role (04-03) manual: read depth in the source-library row's field list.

### TEST

- [x] `build-agent-defs.ps1` regenerated the block into all eight carriers; `ship-pr`'s gate runs the
  `-Check` drift test and the suites.

### DEPLOY: feat/4554-references-read-depth

Inside this repo the shared `knowledge-lookup` block and two lifehub playbooks gain a field and a floor.

**Score:** 1

#### What makes this deploy extra special

Every specialist carrying the [`knowledge-lookup`](../../plugins/dkj-subagents/subagent-shared/knowledge-lookup.md) block now records each reference row's **read depth** (full text, abstract, summary or not opened), so a later session can find the rows still waiting to be re-opened. The behavioural analyst marks a mechanism *established* only when at least one linked source is graded moderate or high and was read beyond its abstract; otherwise it is *mixed* at best. Prevents the failure measured in a first live round: a mechanism marked *established* on one low-graded narrative review (#4554).

**Score:** 2

#### Pull Request

References rows: read depth field and an evidence floor for established

