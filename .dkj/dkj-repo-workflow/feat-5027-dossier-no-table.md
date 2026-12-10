## feat/5027-dossier-no-table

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

Resolves #5027: the owner's rule that a wiki page carries no table, applied to the encyclopedia layout
of #5020, and the three rules that still asked for a table brought in line.

### CREATE

- [x] The layout's "deliberately leaves out" paragraph gains *no table*: a list in the body, or a store
  with properties the dossier links to; a folder note's `.base` view is out of scope.
- [x] #4564 *Data lives once* now reads "in the dossier body, as a list, never a table".
- [x] The naming-clash grid goes to a store with properties, not a table.
- [x] *Interests* live in a list, one line per interest.
- [x] After the owner pointed at a hub dossier as the example: a store's data is shown as an embedded,
  filtered view of that store under its own `##` section, not only linked; the rule is against a table
  typed into the page.

### TEST

- [x] `grep` across `dkj-specialists-lifehub` for "inline table", "table in the dossier" and
  "Interests": no remaining text asks for a table in a dossier body.

### DEPLOY: feat/5027-dossier-no-table

A dossier no longer carries a table typed into the page: Ian writes what would have been one as a list
in the body, or as a store with properties whose filtered view the dossier embeds, and the three rules that asked for a table in a
dossier now say the same
([#5027](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5027)).

**Score:** 3

#### What makes this deploy extra special

A hub owner sees new dossier writes come without tables, and an Interests dossier as a list, the first
time Ian writes one.

**Score:** 3

#### Pull Request

Ian's manual: a dossier (wiki page) carries no table

