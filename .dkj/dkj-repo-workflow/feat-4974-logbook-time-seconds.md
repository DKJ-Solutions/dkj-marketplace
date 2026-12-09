## feat/4974-logbook-time-seconds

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

Carry the owner's decision of 2026-12-09 (comment on #4966) into every place the tree prescribes a
Logbook Update's time: local `HH:MM:SS`, older `HH:MM` stays valid and is padded with `:00` by a view.

#### Judged: agenda-sync keeps `HH:MM`

`agenda-sync` writes the agenda store's time property (`Tijd`), not the Logbook's, and writes no
Update. The decision is about the Logbook's Event date column, so the agenda's format stays as it is.

### CREATE

- [x] Ian's manual (#4919 and #4962/#4967 bullets): the Update's time is local `"HH:MM:SS"`, seconds
  the source lacks are `00`, an older `"HH:MM"` stays valid and is padded by a view, never rewritten.
- [x] `inbox-sweep`: a mail's sent time is written as `"HH:MM:SS"`.

### TEST

- [x] Doc-only change: a grep over `plugins/` for `HH:MM` not followed by `:` leaves only the manual's
  own "older value" clause and agenda-sync's agenda time, judged above.

### DEPLOY: feat/4974-logbook-time-seconds

A life hub's Logbook Update now carries its time of day as local `HH:MM:SS`, so the date and time
columns read together as a full timestamp; an older `HH:MM` value stays valid and a view pads it with
`:00` ([#4974](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4974)). Ian's manual and the
`inbox-sweep` skill prescribe the new format; the agenda's own time property is unchanged.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner reads each Logbook event at the second it happened, and nothing they logged before
has to change.

**Score:** 2

#### Pull Request

lifehub: a Logbook note's Time is HH:MM:SS (local), older HH:MM stays valid

