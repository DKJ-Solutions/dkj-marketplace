## feat/4781-someday-round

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

Inbound #4781 (feature-inbound): a quarterly round that puts someday cards older than a threshold to the
owner, one decision each. Built as its own skill rather than a step in `task-phases`, because
`task-phases` runs unattended and this round writes nothing without the owner's answer.

### CREATE

- [x] `skills/someday-round/SKILL.md` (Astrid): settings (phase value, age threshold, dossier heading,
  how a card is closed), fetch oldest first, one menu per card (keep / plan / to the dossier / stop), the
  dossier move (closed via archive, never the done box, so `tasks-to-dossier` does not log it as
  finished), hard limits, report.
- [x] Registered where lifehub skills are enumerated: Astrid's manual, `settings-lookup.md`, and the
  vault-write rule in Ian's manual.

### TEST

- [x] A skill page with no script, so no suite of its own; the integrity and doc gates run through
  `ship-pr`.

### DEPLOY: feat/4781-someday-round

The lifehub gains a `someday-round` skill: once a quarter it puts every someday task card older than the
settings' threshold to the owner, one at a time, to keep, plan with a deadline the owner gives, or move
into its dossier as a line under a *Someday* heading and archive. Nothing is written without the owner's
answer, and a moved card is archived rather than ticked done.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner whose task board drowns in old someday wishes gets a round that clears them out, one
decision per card, without losing any.

**Score:** 3

#### Pull Request

A quarterly someday-round skill puts old someday cards to the owner: keep, plan, or to the dossier

