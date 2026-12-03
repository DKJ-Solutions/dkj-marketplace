## docs/4745-dossier-aliases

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

Inbound #4745: a consumer vault carried no `aliases` on any dossier, so a person dossier was findable
by its file name alone. Ian's manual gains one vault-only rule beside the dossier-name rules. Not the
small-change lane: a manual is shared core, so Edith and Sebastian review.

### CREATE

- [x] Ian's manual: the aliases rule for a person dossier and an abbreviated dossier, and an alias
      counting for the one-name test (#4504)

### TEST

- [x] Edith (copy edit) and Sebastian (security) on the diff: Obsidian wording and the one-name
      test named consistently; an alias from a source is foreign text under #4638, and an alias
      match is reported to the owner rather than merged
- [~] the lint and test gates: dropped as a step, open-pr runs them itself and refuses the PR on a failure

### DEPLOY: docs/4745-dossier-aliases

Ian's manual now has him set `aliases` on a vault dossier: a person dossier gets the person's full
name where the dossier or a linked source states it plus any nickname the owner gives, and a dossier
named by an abbreviation gets its spelled-out form; an alias also counts for the one-name test
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4745).

**Score:** 1 -- it prevents a duplicate dossier made under a second name, which a consumer vault
risked because no dossier carried an alias and the quick switcher found a person by first name only.

#### What makes this deploy extra special

A lifehub user on a markdown vault finds a person dossier by full name or nickname once Ian has placed
or touched it; a Notion hub is unchanged.

**Score:** 1

#### Pull Request

Ian: a vault dossier carries aliases for its other names


