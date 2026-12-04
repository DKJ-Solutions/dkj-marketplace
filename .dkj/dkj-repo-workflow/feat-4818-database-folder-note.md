## feat/4818-database-folder-note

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

Inbound #4818: a database folder may keep its own folder note inside it. Verified on pickup: Ian's
manual referred to "the one-overview-then-subfolders rule" (the library bullet) without stating it, and
every store read takes "the files directly in the store folder", so a folder note there would be read as
a row by the lifehub skills; the shared `vault-check` would also report it as an orphan.

### CREATE

- [x] Ian's manual: a new bullet under the vault rules states the database-folder layout (one `.base`,
      its `_rules.md`, its rows or grouping subfolders, at most one folder note) and that a folder note is
      never a row; the library bullet's dangling reference now points at it.
- [x] `vault-check`: a named node folder's own folder note (`<folder>/<folder>.md`, directly in it) is
      not a node, like `_rules.md`; a branch's folder note deeper down still is. Docstring and SKILL.md
      follow.

### TEST

- [x] `scripts/tests/vault-check.tests.ps1`: a new case (database folder note exempt, `Body/Body.md`
      still an orphan node); 17 passed, 0 failed.

### DEPLOY: feat/4818-database-folder-note

A life hub on a markdown vault may keep a database's own page inside its folder as its folder note (`<folder>/<folder>.md`), so the file explorer shows the name once. Ian's manual now states the database-folder layout and that a folder note is never a row, and the lifehub `vault-check` no longer reports such a note as an orphan ([#4818](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4818)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who already keeps this exemption locally can drop it once they take the release.

**Score:** 2

#### Pull Request

Ian: a database folder may hold its own folder note beside the .base

