## feat/4700-wordcount-threshold-signal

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

### CREATE

- [x] `dossier-wordcount` SKILL.md: the intro calls the threshold a signal, not a hard limit; Mode 1 step 3 asks per page over it for either a split along a section that is its own topic or one line on why it stays long, never a split sized to the number.
- [x] Ian's manual (04-03): the word-ceiling rule mirrors the same wording.
- [x] `count-words.ps1`: the `OVER:` line no longer tells the writer to propose a split (ASCII only; the suite asserts only its `OVER` prefix).

### TEST

- [x] Read back against the issue's three proposal bullets; `ship-pr` runs the gates and the `dossier-wordcount` suite.

### DEPLOY: feat/4700-wordcount-threshold-signal

`dossier-wordcount` now treats a dossier's split threshold as a signal, not a hard limit: a page over it
is flagged with either a split along a section that is a topic of its own or one line on why it stays
long, and a split sized only to get under the number is never proposed
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/dossier-wordcount/SKILL.md),
[#4700](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4700)). Ian's manual says the same.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner no longer gets split proposals for long dossiers that are fine as they are (a coherent
piece of advice, a finished dossier, a closed log); a hub that carried this rule on its own rules page
can drop it once this release lands.

**Score:** 3

#### Pull Request

dossier-wordcount: the split threshold is a signal, not a hard limit

