## feat/4986-logbook-about-property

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

Issue #4986 plus its two same-day comments: a Logbook entry names its subject in one property,
`About`, which replaces `Dossier`, `Issue` and `Person` on Logbook entries only, is required, and links
only a note. Scope is the writers (Ian's manual, the lifehub skills, the shared hub-issues block, the
Stop hook). `vault-check`'s script is split off to #4989; `Date`/`Time`/`Created` is #4988.

### CREATE

- [x] Ian's manual: the subject rule rewritten to `About`, and every Logbook bullet that named `Dossier`, `Issue` or a person field (finished task, task-added entry, contact moment, story link, hub-issue pair, problem/solution pair, story-page table)
- [x] Skills: inbox-sweep, inbox-sync, tasks-to-dossier, someday-round, log-mental-block, obsidian-issues-sweep, agenda-sync's hub-findings; vault-check's SKILL.md cites the renamed rule and #4989
- [x] Shared source `hub-issues-tracker.md` rewritten and regenerated into the seven lifehub subagents
- [x] Stop hook prompt (`hooks/hooks.json`) asks for `About` instead of `Issue`/`Dossier`

### TEST

- [x] `build-agent-defs.ps1 -Check`: all shared blocks in sync
- [x] `hooks.json` parses as JSON
- [x] No reference to the old rule title *subject in a relation field* is left outside the changelog history

### DEPLOY: feat/4986-logbook-about-property

The lifehub team now writes a Logbook entry's subject in one property, `About`, instead of `Dossier`,
`Issue` or `Person`: Ian's manual, every skill that writes or moves a Logbook entry, the shared
hub-issue rule in the lifehub subagents and the Logbook Stop hook. `About` is required, never empty, and
links only a note (never a folder-note, `.base` or `_rules.md`); a hub issue is linked there too. Tasks
and other databases keep their own `Dossier`. `vault-check` still reads the older fields until #4989.

**Score:** 1

#### What makes this deploy extra special

A life-hub owner whose vault moved to `About` stops getting new entries in the old properties, which
their own vault check then had to convert. A hub that has not migrated gets `About` on new entries and
should add it to its Logbook schema.

**Score:** 4

#### Pull Request

lifehub: a Logbook entry links its subject in one property, About

