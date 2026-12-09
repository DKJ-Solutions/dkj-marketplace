## feat/4962-logbook-created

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

Inbound #4962, revising #4952 by the owner's decision of 2026-12-08: an Update's date and time say when
the event happened; a new created property says when the entry was written. Verified on pickup: #4952's
rule is the bullet in Ian's manual (`specialist-04-03-manual.md`), and `inbox-sweep` is the only lifehub
skill that writes Updates.

### CREATE

- [x] Ian's manual: #4952's "time of writing" bullet replaced by the two-property rule -- time is the
  event's own or empty, `Created` (hub-named) is filled by the writer with `"YYYY-MM-DD HH:mm:ss"`, older
  entries stay empty, `file.ctime` is no stand-in.
- [x] `inbox-sweep`: an Update it writes fills the created property itself.

### TEST

- [~] No suite reads this prose; ship-pr's gate covers the docs checks. Dropped as an own step
  (davekokbwj session, 2026-12-09).

### DEPLOY: feat/4962-logbook-created

Ian's manual and `inbox-sweep` now keep when a logbook entry happened apart from when it was written,
revising #4952.

**Score:** 2

#### What makes this deploy extra special

A life hub's logbook no longer shows a moment that never existed: the time property holds only the
event's own time (or stays empty), and a new created property (`Created` by default) holds when a
session or skill wrote the entry, as `"YYYY-MM-DD HH:mm:ss"`. Add the property to your updates store's
schema to have it filled; entries from before stay empty.

**Score:** 3

#### Pull Request

lifehub: a logbook entry keeps when it happened apart from when it was written

