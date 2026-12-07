## feat/4908-database-card-topic-folder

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

Inbound #4908: a task card whose first Dossier is a database's folder note goes in a topic subfolder of
that database. Verified against the source: no "page next to a `.base` → flat in Tasks" row exists here;
under #4902 such a card counted as a container and went to `<Tasks folder>/<area>/`. The new rule
replaces that for a database that holds rows; a container of containers keeps the area folder.

### CREATE

- [x] Ian's manual: the placement rule under *A task card at a story is a chapter of its book*, and the
  topic subfolders allowed in *A database folder holds its overview*.
- [x] `inbox-sync` and `task-phases` (its yearly copy): the placement line names the topic subfolder.

### TEST

- [x] The other card readers (`agenda`, `someday-round`, `tasks-to-dossier`, `dossier-wordcount`)
  already read every card under the Dossiers store by its identifying property, so a topic subfolder
  needs no change there.

### DEPLOY: feat/4908-database-card-topic-folder

Lifehub: a task card whose first Dossier is the folder note of a database that holds rows now goes in a
topic subfolder of that database (`<database folder>/<topic>/<card>.md`) instead of the Tasks area folder,
in Ian's manual, `inbox-sync` and `task-phases` (#4908).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner sees new cards for a database page land beside that database, where they look for them.

**Score:** 3

#### Pull Request

lifehub: a card at a database folder-note goes in a topic subfolder of that database

