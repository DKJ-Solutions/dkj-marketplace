## feat/4713-specialist-anatomy-page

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

#4713: a wiki-style page on the product site that maps the five files one specialist is built from
(subagent def, manual, persona, knowledge, lens). A visible result, so the branch parks for the owner's look
and does not merge on its own.

**One source** (the owner, December 2, 2026): the text lives in the owner's lifehub vault, never as a copy in
this repo; the product page is only its rendering, so the two cannot drift.

### CREATE

- [x] the wiki text is the vault note `dave/Dossiers/Specialist-anatomie.md` (Dutch, as the vault is), under its parent dossier; a first `plugins/dkj-specialists/ANATOMY.md` copy was removed again for the one-source rule, and the teams README names the page
- [x] `Get-SpecialistAnatomyNotePath`: `LIFEHUB_VAULT`, else the Obsidian vault under Documents, the lifehub repo's own convention; no path stored in this public repo
- [x] `Format-SpecialistAnatomyPageHtml` in `scripts/lib/dev-pages-lib.ps1`: frontmatter and status quote dropped, each section a card in a `.grid-3`, the table across the row and stacking on a narrow card, drawn by the house markdown renderer
- [x] the route `/plugins/dkj-specialists/anatomy` in `serve-consumer-dashboard.ps1`, and a link card above the teams on the group page

### TEST

- [x] `dev-pages.tests.ps1`: the group page links it, the page renders the file under its trail with no lead, the path resolver both ways, a missing note is a warning naming `LIFEHUB_VAULT` and no path (842 passed)
- [x] looked at in the browser on the restarted product server: no console error; the brand book's fit alarm still reports the page taller than one screen, which a wiki page of this length is
- [ ] the local gate through `open-pr`

### DEPLOY: feat/4713-specialist-anatomy-page

The product site has a wiki page, `/plugins/dkj-specialists/anatomy`, that sets the five files of one specialist side by side: what each is, who reads it, when, where it lives and who changes it, the three differences readers mix up most, and why the knowledge pages exist. Its one source is a note in the owner's lifehub vault (`LIFEHUB_VAULT`, else the Obsidian vault under Documents), read on every request, so no copy lives in this tree to drift from it; without the vault the page says so.

**Score:** 2

#### What makes this deploy extra special

N/A: the product site is this repo's own development server, not something a consumer runs.

**Score:** 1

#### Pull Request

Info page mapping subagent def, manual, persona, knowledge and lens


Closes #4713