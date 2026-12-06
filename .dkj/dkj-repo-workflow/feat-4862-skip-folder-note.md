## feat/4862-skip-folder-note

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

Ian's manual already says a folder note is not a row (#4818); the skills that read a vault folder as rows
did not repeat it at the point of reading, so `agenda-sync` could match `Agenda/Agenda.md` as a hand-made
row or move it into a group.

### CREATE

- [x] `agenda-sync`: the vault read names the folder note as not a row -- never matched, no `Google ID`, never moved.
- [x] `agenda`: the Agenda read and the Tasks duplicate check skip the folder note.
- [x] `inbox-sweep`: the duplicate search in a database folder skips its folder note.

### TEST

- [x] Prose-only change to three skill pages; read back in the diff. The gates run in `ship-pr`.

### DEPLOY: feat/4862-skip-folder-note

The vault skills that read a database folder as rows -- `agenda-sync`, `agenda` and `inbox-sweep` --
now skip that folder's own folder note (`<folder>/<folder>.md`), so a sync never gives it a `Google ID`
or moves it into a grouping subfolder (#4862).

**Score:** 1

#### What makes this deploy extra special

A vault owner who gave a database folder its own folder note no longer needs a bridge in their own
`agenda-sync` settings to keep the sync from treating that page as an Agenda row.

**Score:** 2

#### Pull Request

Vault skills skip a database folder's own folder note

