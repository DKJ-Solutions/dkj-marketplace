## docs/4817-ian-avoid-chase-taste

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

- [x] Ian's manual: a new rule gives every basic-need root in a motivation tree two headings, Avoid and
  Chase (never a folder level or a table), and the root exemption of the layer rule names them.
- [x] Ian's manual: the collection rule (#4525) becomes the taste rule. A record goes in the taste table,
  a finished experience is an archived dossier (#4802), and an idea goes under Inspirations. The catalog
  rule's pointer follows.
- [x] Ian's agent def: the one-line placement summary follows the taste rule.
- [~] Point 2 of #4817 (Experiences beside Motivation) was dropped. The consumer withdrew it on the issue.

### TEST

- [x] Docs only. The gates in `ship-pr` judge the manual and the agent def.

### DEPLOY: docs/4817-ian-avoid-chase-taste

Ian's manual places two things differently in a life hub. In a hub whose roots are basic needs, each
root dossier carries two headings, Avoid and Chase, with a trigger under Avoid (#4817). And what the
owner has watched or heard is a row in the hub's taste table, no longer a separate collection database.
A trip made is an archived dossier, and an idea for one goes under Inspirations (#4525, #4817).

**Score:** 2

#### What makes this deploy extra special

A life-hub user whose hub keeps a separate collection layer sees Ian stop adding to it. Records go to
the taste tables instead, and that user notices it the first time Ian places a film or a track.

**Score:** 3

#### Pull Request

Ian's manual: Avoid/Chase per basic need, collections fold into taste

