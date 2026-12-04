## feat/4816-gifts-view-embed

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

Inbound #4816, built on #4819 (people moved into a People store): the gifts section the one-place
rule names is a per-person view of the gift-ideas store, embedded on the person page.

### CREATE

- [x] Ian's manual, under *A person has one place in the hub*: the gift-ideas store keeps one view
      filtering on the embedding page, grouped by status, and every person page with a ring embeds it;
      Ian adds that section when he creates a person page. View and field names stay the hub's.

### TEST

- [x] Reviewed the diff: no consumer path, view name or personal information named.

### DEPLOY: feat/4816-gifts-view-embed

The lifehub's information-architect manual now says a person page's gifts section embeds one per-person view of the gift-ideas store, filtered on the page it sits in, so a person's ideas appear there without a list kept by hand, and Ian adds that section when he creates a person page ([#4816](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4816)).

**Score:** 2

#### What makes this deploy extra special

A hub owner no longer keeps the gifts-embed rule locally; Ian adds the section from the shared manual.

**Score:** 2

#### Pull Request

Ian: a person page's gifts section embeds a per-person view of the gift-ideas store

