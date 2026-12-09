## feat/4992-hub-issue-logbook-table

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

Inbound #4992: a hub issue note ends with the same logbook heading and `base` block a story carries
(#4969), and every later write to the issue goes above it. Writers of a hub issue: Ian's manual,
`obsidian-issues-sweep` (new issue, closing line, owner's question), `agenda-sync/hub-findings.md`
(routines filing a finding), and `obsidian-issues-sweep-decisions` (where it finds the question).
#4990 (Location on log notes) is parked on #4988, which rewrites the same writers; this branch touches
no logbook property, only the issue note's layout.

### CREATE

- [x] Ian's manual: new bullet *a hub issue shows its own Logbook notes the same way, as its last section*
- [x] `obsidian-issues-sweep`: a new issue file ends with the logbook section; the closing line and the owner's question go above it
- [x] `hub-findings.md`: a routine's new issue ends with the section; a later observation line goes above it
- [x] `obsidian-issues-sweep-decisions`: the question it looks for sits above the logbook heading

### TEST

- [x] Prose only, no script changed: the plugin-integrity and suite gates run in `ship-pr`.

### DEPLOY: feat/4992-hub-issue-logbook-table

In a markdown-vault life hub, a hub issue note now ends with the same Logbook `base` table a story
carries, listing every log note whose `About` links the issue. Whoever later adds a line to the issue
(a status, a question, a decision, the closing line) writes it above that table, so it stays last
([#4992](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4992)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner opening a hub issue sees when it was found and when it was solved right on the issue,
instead of hunting the log for notes that point at it.

**Score:** 2

#### Pull Request

lifehub: a hub issue shows its Logbook notes in an embedded table at the bottom

