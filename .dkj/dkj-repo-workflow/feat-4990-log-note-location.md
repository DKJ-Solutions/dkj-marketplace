## feat/4990-log-note-location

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

Issue #4990 (feature-inbound): a consumer hub gave every note in its log folder a real `Location`
property naming its subfolder, replacing a `.base` formula. Same writers as #4988, same pattern: one
rule in Ian's manual, each writer cites it.

### CREATE

- [x] Ian's manual: new Update-rules bullet *A log note names its own subfolder in a location property*; the bank-import transaction bullet, the task-card-into-log-note passage and the hub-issue bullet's property list name it too
- [x] Writers cite it: the Stop-hook prompt (`hooks.json`), `inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep` (opening and closing note), `tasks-to-dossier` (the move and its never-list)

### TEST

- [x] `hooks.json` still parses as JSON
- [x] Grep: no other lifehub writer lists the origin or received property, so none is missed; `vault-check` enumerates no required Logbook properties, so nothing there contradicts the new rule
- [x] The gates run in `ship-pr`

### DEPLOY: feat/4990-log-note-location

Every lifehub writer of a log note now fills a `Location` property with the log subfolder the note
lands in (`Logbook` for a Logbook entry, `Transactions` for a bank-import transaction), where the hub's
log folder has that property. A note moved into the log folder or between its subfolders takes its new
folder's value in the same step. A hub without the property is untouched.

A life hub whose log table shows `Location` as a real property gets it written by every skill and by the Stop hook, instead of a session filling it in afterwards.
**Score:** 2

#### What makes this deploy extra special

N/A
**Score:** N/A

#### Pull Request

lifehub: every log note carries a Location property naming its folder

