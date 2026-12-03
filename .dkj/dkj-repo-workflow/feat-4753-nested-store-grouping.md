## feat/4753-nested-store-grouping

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

Issue #4753: a store may declare a nested grouping (a second level under a grouping folder, by year
or by month of a date), read two levels deep; every other store stays one level deep. The rule lives
in Ian's manual (*A store may declare a grouping*), and every lifehub vault reader points at it.

### CREATE

- [x] Ian's manual: nested grouping, read depth, write and move into the second level, month folder
      under the file-name rule, the #4742 split rule and the relation-target rule two levels deep
- [x] agenda-sync: SKILL step 1 vault read and move, settings-lookup's grouping section, vault-schema's
      database folder for any depth
- [x] Every other lifehub vault reader (agenda, ai-radar, dossier-wordcount, inbox-sweep, inbox-sync,
      obsidian-issues-sweep, obsidian-issues-sweep-decisions, task-phases, tasks-to-dossier) reads
      "as deep as the store's grouping goes" instead of "direct subfolders"

### TEST

- [x] Diff read end to end: no remaining "direct subfolders" statement that would miss a second
      level; the generated subagent files are untouched. The gates run in ship-pr.

### DEPLOY: feat/4753-nested-store-grouping

A lifehub store may now declare a nested grouping: per value of its first grouping, a second level by
the year or the month of a date field (with a folder-name pattern such as `MM <month name>`). Such a
store is read two levels deep and new or moved rows go into the second-level folder; every other store
is still read one level deep. `agenda-sync` and every other vault reader follow the same rule.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner can split a growing Agenda folder (one-off appointments by year, yearly ones by month)
without the next sync missing those rows and recreating them flat.

**Score:** 3

#### Pull Request

A store may declare a nested grouping, read two levels deep

