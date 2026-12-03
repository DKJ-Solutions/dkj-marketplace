## docs/4755-one-place-per-person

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

Inbound #4755: carry "a person has one place in the hub" in Ian's manual, replace the
`Gifts <person>` child-dossier example under #4504, and regroup the gift-ideas store by year
instead of per recipient (#4667). Grep of `plugins/` found no skill describing a per-person store.

### CREATE

- [x] Ian's manual: the #4667 per-recipient bullet replaced by the one-place-per-person rule, the
  gift-ideas store grouped by year of its added date with *for whom* as a relation
- [x] Ian's manual: the #4504 `Gifts <person>` example replaced by the section-in-the-person-dossier shape
- [x] Ian's manual: "a folder per person" dropped from the #4735 examples of folders a skill creates

### TEST

- [x] Grep over `plugins/` for `Gifts <`, `recipient`, `per person`, `#4667`: no remaining per-person
  store or gifts child dossier outside the edited bullets
- [~] No suite covers manual prose; ship-pr's gate runs the integrity checks

### DEPLOY: docs/4755-one-place-per-person

Ian's manual now gives a person one place in a life hub, their person dossier: another store names them
with a relation, stable per-person facts (gift occasions, wish list) are a section of that dossier rather
than a `Gifts <person>` child, and the gift-ideas store is grouped by year of its added date instead of
per recipient
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4755).

**Score:** 2 -- it replaces the per-recipient folders of #4667 and the gifts child dossier of #4504,
which made one person exist three times in a consumer hub.

#### What makes this deploy extra special

A lifehub user's gift ideas are filed by year and linked to the person's dossier; an existing vault
keeps its per-person folders until the owner moves them.

**Score:** 2

#### Pull Request

Ian: a person has one place in the hub, their person dossier

Plugins: dkj-specialists-lifehub

