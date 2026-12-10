## feat/5031-encyclopedia-test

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

Inbound #5031: the consumer's placement test, verified against the tree. Ian's manual carries the
encyclopedia layout (#5020) but no test that a note which cannot take it is a writing or a placement
problem.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): a new hard rule right after the encyclopedia layout,
      naming the test, its two outcomes, and the two failures that produced it.

### TEST

- [x] Docs only; no script or check reads this rule. The gates run in `ship-pr`.

### DEPLOY: feat/5031-encyclopedia-test

Ian now asks, before placing or keeping a note among a hub's dossiers, whether it can be written as an
encyclopedia article in the #5020 layout. A no means the note is rewritten until it can, or moves to
where its form fits (a log, a collection list, an idea store); a subject note that fails the test is
never kept as it is
([manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[#5031](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5031)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees fewer dossiers that are only a title and a code block, or a chapter title that
means nothing outside its book: Ian rewrites them or moves them out of the subjects.

**Score:** 2

#### Pull Request

Ian's manual: the encyclopedia-article test decides whether a note belongs among the subjects

