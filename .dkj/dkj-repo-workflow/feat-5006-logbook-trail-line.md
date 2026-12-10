## feat/5006-logbook-trail-line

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

Inbound #5006 from a consumer life hub: a page's Logbook was a `base` code block (#4920, #4969; the
hub-issue copy #4992) that queries the logs that still exist, so a log removed or moved took its trace
off the note. The ask: every writer of a Logbook entry writes one fixed trail line under `## Logbook`
in every note of its `About`, instead of the block. Verified on pickup: the rule still stood in Ian's
manual and in six writer skills. The consumer side (its own check, the backfill) is already done.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): the `base`-block rule is replaced by *A log leaves a
  trail line in its subject*, with the line's form, the heading made with the first line, the dead
  `|log]]` link as expected, and a text check leaving the `## Logbook` section out. The hub-issue rule
  (#4992) keeps "last section" over trail lines. The task-card, `About` and hub-issue Update rules
  now point at the trail line, not a table.
- [x] The writer skills `tasks-to-dossier`, `inbox-sync`, `inbox-sweep`, `log-mental-block`,
  `obsidian-issues-sweep` and `agenda-sync/hub-findings.md` write the trail line at the step that writes
  the entry.
- [x] The shared `hub-issues-tracker` block names the trail line, and `build-agent-defs.ps1` regenerated
  its seven lifehub subagent copies.

### TEST

- [x] Docs only: the diff was read against the issue's ask line by line. `ship-pr` runs the integrity
  gate and the suites.

### DEPLOY: feat/5006-logbook-trail-line

A Logbook entry now leaves a dated trail line in every note of its `About`, under `## Logbook`, newest
first (`- <date> · <Type> · <what happened> ([[<log>|log]])`). This replaces the embedded `base` table
on story pages and hub issues (#5006). Ian and every skill that writes a log write the line in the same
turn. A note with no logs carries no `## Logbook` heading, and the line stays when its log is removed.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner's notes keep their own record of what changed them and when, even after a log is moved
or deleted. Hubs that still carry the `base` block keep it until they backfill the lines.

**Score:** 3

#### Pull Request

lifehub: a log leaves a dated trail line in its dossier, replacing the embedded Logbook table

