## fix/5021-dossier-event-list-rule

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

Resolves #5021 per the owner's recorded decision: narrow #4394 to the long-form rule, keep its
"super compact" bar for the History prose, retire its event-list shape in favour of #5020's layout.

### CREATE

- [x] Ian's manual: the #4394 bullet rewritten as *Extensive material does not go into the hub*, the
  conclusion sentence placed in the layout's own section, the compact bar moved to the History prose,
  and the event-list shape named as retired (#5021).
- [x] Ian's subagent def: the same rule restated there now names the encyclopedia layout instead of a
  dated event list.

### TEST

- [x] `grep` for `#4394` and "event list" across `dkj-specialists-lifehub`: no remaining text asks for
  a dated event-list body; `tasks-to-dossier`'s "Compact ... (#4394)" line governs a trail line and
  still holds.

### DEPLOY: fix/5021-dossier-event-list-rule

Ian's manual no longer contradicts itself on a dossier's shape: the old rule that a dossier body is a
dated event list (#4394) is retired in favour of the encyclopedia layout (#5020), and what still stood
of it is kept, so extensive material still goes to the long-form folder with a one-sentence conclusion
and a link, and the History prose is still written super compact
([#5021](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5021)).

**Score:** 2

#### What makes this deploy extra special

A hub owner whose Ian wrote dossiers as dated lists sees new writes follow the article layout instead,
which they only notice once somebody points it out.

**Score:** 2

#### Pull Request

Ian's manual: narrow the #4394 event-list rule to the encyclopedia layout

