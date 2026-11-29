## feat/4580-agenda-sync-vault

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

Resolves #4580: `agenda-sync` wrote its Agenda to a Notion database only, so a life hub moving to a
markdown vault could not move its Agenda. Chosen: extend the skill the way #4579 extended
`notion-issues-sweep` (the settings name the store; only the fetch and the writes differ), and bring
`/agenda` along in the same branch, because it reads and writes the same Agenda and would otherwise keep
writing new rows to Notion after the move.

### CREATE

- [x] `skills/agenda-sync/SKILL.md`: the settings name the store (a Notion data source and view, or a
  vault folder and file-name pattern); the columns are frontmatter keys in the vault; fetch reads the files
  locally; a new row is a new file; an update edits frontmatter keys only; Vervallen and Gesignaleerd are
  keys; nothing is deleted in either store; the stop line covers a missing folder. A duplicated "Hard
  limits" heading is gone.
- [x] `skills/agenda/SKILL.md`: reads a vault Agenda, writes a new date as a new file and moves a yearly
  date in the file's Datum key; with the Agenda in the vault it creates no Tasks card, because a Notion
  relation cannot point at a file.
- [x] `skills/agenda-sync/settings-lookup.md`: its boundary line names `agenda-sync` as working on either
  store since #4580.

### TEST

- [x] Read the diff: the procedure (Google as source, never delete, Vervallen, signals reported once and
  never fixed) is unchanged; only step 0, the fetch and the writes name the two stores. No path, ID or
  personal value in the plugin. Both descriptions stay under the 250-character listing cap. Link and
  integrity checks run in ship-pr's gate.

### DEPLOY: feat/4580-agenda-sync-vault

`agenda-sync` and `agenda` in `dkj-subagents-lifehub` now also work on a life hub's Agenda kept as
markdown files in a vault: the sync reads the files locally, writes a new event as a new file and an
update as frontmatter keys, and still deletes nothing; the settings say which store holds the Agenda
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/agenda-sync/SKILL.md), #4580).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its Agenda out of Notion and keep the unattended calendar sync running, without
Notion's hourly quota.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: agenda-sync writes to a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

