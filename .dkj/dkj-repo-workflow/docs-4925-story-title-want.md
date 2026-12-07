## docs/4925-story-title-want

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

Inbound #4925, a follow-up to #4834: Ian's naming rules for a story gain the want-not-problem rule, with
the Avoid-side phrasing and the Mind/battles exception. No mass rename.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): a new sub-bullet under the story-title rule (#4834)
  stating that a story's title names the goal, with the Avoid-side case, the battles exception, the
  need going in Reflection, and rename-on-touch with the old name kept as an alias.

### TEST

- [x] Docs-only change; `ship-pr`'s gate checks the manual (integrity, links, contract).

### DEPLOY: docs/4925-story-title-want

Lifehub: a story's title now states what the protagonist wants, the goal rather than the problem (*A PC that just starts*, not *The PC that won't start in the morning*), so it is obvious which story a new note belongs to. A story on the Avoid side names what is there once the irritation is gone, the battles under Mind keep a title that records what is happening, and the need goes in Reflection, not the title. Existing titles change only when Ian touches the story anyway, keeping the old name as an alias. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4925).

**Score:** 3

#### What makes this deploy extra special

Placing a note in a life hub gets easier: a story title phrased as the goal tells at a glance which story the note belongs to.

**Score:** 2

#### Pull Request

Lifehub: a story's title states what the protagonist wants

