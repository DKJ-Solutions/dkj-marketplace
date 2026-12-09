## feat/4967-logbook-time-never-empty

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

#4967: the owner decided on 2026-12-09 that a new Logbook note always carries its time, which revises
the "empty when untimed or whole-day" rule #4962 had just landed. Searched the lifehub plugin for every
writer of the rule: only Ian's manual states it. `inbox-sweep` always has the mail's sent time, and
`agenda-sync` writes the agenda, not the Logbook, so neither changes.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): the #4919 bullet no longer leaves the time out for
      a source without one, and the #4962 bullet says a new Update's time is never empty -- the event's
      own time, else the moment it was observed, else the moment of writing. `Created` is unchanged.

### TEST

- [x] Doc-only change; `ship-pr`'s gate runs the integrity checks and suites.

### DEPLOY: feat/4967-logbook-time-never-empty

In a life hub, a new Logbook (Update) entry now always carries its time: the event's own time, or
for an untimed or whole-day event the moment it was observed, and only where nothing earlier shows, the
moment of writing ([#4967](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4967), revising
#4962's empty-when-untimed rule). `Created` still records when the entry was written.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees a time on every new log entry instead of a blank one for whole-day or untimed
events.

**Score:** 2

#### Pull Request

lifehub: a new Logbook note's Time is never empty

