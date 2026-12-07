## feat/4918-gift-store-optional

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

Issue #4918: Ian's manual assumes every hub keeps a gift-ideas store and gives every person page a
gifts section embedding it. Make the store optional, read from the hub's settings, the way the
`agenda` skill already does.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`, *A person has one place in the hub*): a paragraph
      making the gift-ideas store optional; without one, an idea is a chapter of the person's
      occasion book under the gifts container, and a person page gets no gifts section or embed.

### TEST

- [x] Docs only; `ship-pr`'s gate runs the integrity checks and suites. The `agenda` skill's
      existing "Without a gift-ideas store, both gift steps are skipped" already agrees, so no other
      file changes.

### DEPLOY: feat/4918-gift-store-optional

Lifehub: the gift-ideas store is now optional. Where a hub's settings name none, Ian files a gift idea as a chapter of the book for that person and occasion under the gifts container, and gives a new person page no gifts section, so it never embeds a store that does not exist.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who keeps gift ideas as chapters of a per-year gifts book no longer gets a dead gifts embed on every new person page.

**Score:** 2

#### Pull Request

Ian's gift-ideas store and gifts section become optional

