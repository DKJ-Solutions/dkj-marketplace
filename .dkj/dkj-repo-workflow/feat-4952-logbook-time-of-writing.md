## feat/4952-logbook-time-of-writing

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

Inbound #4952 (owner's decision, 2026-12-08): a logbook entry a session or skill writes always carries
its time. This extends #4919 (time whenever the source has one): when the session itself is the source,
the moment of writing is the source's time. The lifehub skills that write Updates point to Ian's
manual for the rule, so the manual is the one place to change.

### CREATE

- [x] Ian's manual (04-03): a rule under the #4919 one saying an Update about what happens in the
  session carries the time of writing. *Never the time the row was written* still holds for an earlier
  event, and the field stays empty only for an entry without a time or a hand-filled whole-day one.

### TEST

- [x] Docs only; the gates run in `ship-pr`.

### DEPLOY: feat/4952-logbook-time-of-writing

A logbook entry that a session or skill writes about something happening in that session now carries
the time of writing in its time property (#4952). Ian's manual extends the #4919 rule: there the
session is the source, so its moment counts. An earlier event without a time stays empty, as before.

**Score:** 2

#### What makes this deploy extra special

The owner of a life hub sees a time on every entry a session logs, not just a date. Their logbook
reads in order within a day.

**Score:** 2

#### Pull Request

lifehub: a logbook entry a session or skill writes carries its Time

