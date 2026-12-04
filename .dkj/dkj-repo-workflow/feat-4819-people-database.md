## feat/4819-people-database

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

Inbound #4819: a life hub moved people out of the topic tree into a People store. Ian's manual reads
#4500, #4755 and #4779 as a person page in that store instead of a person dossier.

### CREATE

- [x] Ian's manual: the one-place rule, the gifts example, aliases, the #4778 exemption and the ring
      rule rewritten for a People store beside the topic tree (one page per person, grouped by
      relation, ring/relation/contact as fields, a story with someone stays a dossier).

### TEST

- [x] Reviewed the diff: no "person dossier" or "Circles" left in the manual; no consumer path,
      field name or personal information named. The `agenda` skill's mentions stay for #4820.

### DEPLOY: feat/4819-people-database

The lifehub's information-architect manual now keeps people in a People store beside the topic tree, one page per person grouped by relation with ring, relation and contact as fields, instead of person dossiers in a ring tree; a story with someone stays a dossier and links to the person's page ([#4819](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4819)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who moved people out of the topic tree no longer keeps that placement as a local rule; Ian files a person in the People store from the shared manual.

**Score:** 2

#### Pull Request

Ian: people are their own database, not dossiers in the topic tree

Plugins: dkj-specialists-lifehub
