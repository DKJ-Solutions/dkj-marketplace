## docs/4757-name-stands-alone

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

Issue #4757 (inbound from a lifehub consumer): the owner decided that a dossier name says on its own
what it is about, also without its folder, and that this wins over *no word twice in a dossier's path*
(#4380) where the two clash. Small-change lane: one manual, three passages, no script or skill.

### CREATE

- [x] Ian's manual: a new rule *A dossier name says on its own what it is about* above #4380, with
  the test and the owner's examples (Serverconsiderations, AI-products)
- [x] #4380 amended: the one exception is a name that would not stand on its own without the parent's
  word, repeated preferably as a compound, never as a tail (DJ wedding stays refused)
- [x] #4504's clash step 1 names the same exception, so the three rules agree
- [x] #4564's two-word limit: a closed compound counts as one word, like a hyphenated one
- [~] The per-person gifts exception (Gifts <person>) left alone: #4755 replaces that paragraph on
  its own branch

### TEST

- [x] Grep over plugins/dkj-specialists for the #4380 rule restated elsewhere (word twice,
  epeat a word): only Ian's manual carries it, so no other page contradicts the amendment

### DEPLOY: docs/4757-name-stands-alone

Ian's manual now has the rule that a dossier name says on its own what it is about, read with no path
beside it: a generic word such as *Considerations* or *Products* gets its subject folded in
(AI › AI-products). *No word twice in a dossier's path* (#4380) makes that its one exception, and
the two-word limit counts a closed compound as one word.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose dossiers are found through search, the quick switcher, links and the graph view
gets names Ian creates that are readable there, instead of a row of identical *Setup* and *Sources*
entries that only make sense inside their folder.

**Score:** 2

#### Pull Request

A dossier name says on its own what it is about

