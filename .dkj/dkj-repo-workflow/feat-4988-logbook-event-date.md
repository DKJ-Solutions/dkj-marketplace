## feat/4988-logbook-event-date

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

A Logbook entry's two moments move from three fields (`Date`, `Time`, `Created`) into two datetime
properties, `Event date` and `Received at` (#4988, refining #4962). Docs and prompt only: Ian's
manual, the five lifehub skills that write a Logbook entry, and the Stop-hook prompt.

### CREATE

- [x] Ian's manual: the time and created bullets rewritten as one event-datetime property and one received property; Received at always filled, falling back to the Event date value; file names take the day from Event date; transaction notes carry Event date too
- [x] `tasks-to-dossier`, `inbox-sweep`, `inbox-sync`, `obsidian-issues-sweep`, `log-mental-block` write Event date and Received at instead of Date, Time and Created
- [x] the lifehub Stop-hook prompt (`hooks/hooks.json`) asks for Event date and Received at

### TEST

- [x] `hooks/hooks.json` parses as JSON after the edit
- [x] no `Date, Time` / `Created` wording for a Logbook entry is left in the lifehub plugin; the agenda, task and issue stores keep their own properties

### DEPLOY: feat/4988-logbook-event-date

Every lifehub writer of a Logbook entry now fills `Event date` (when it happened, `YYYY-MM-DDTHH:mm:ss`,
or the day alone when the time cannot be known) and `Received at` (when it reached the vault, never
empty: it falls back to the Event date value) instead of `Date`, `Time` and `Created`. A hub on
the old shape keeps working through its own schema names until it migrates, and the other stores keep
their own properties.

A life hub that has migrated its Logbook to the two datetime properties gets entries written in that shape by every skill and by the Stop hook, instead of a session converting them afterwards.
**Score:** 3

#### What makes this deploy extra special

N/A
**Score:** N/A

#### Pull Request

lifehub: a logbook entry carries Event date and Received at instead of Date, Time and Created
