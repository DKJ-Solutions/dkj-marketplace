## feat/4684-dossier-event-updates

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

Inbound #4684: only the task-card half of the dossier-Update rule reached Ian's manual (#4468). Verified
on pickup: the manual carries the card case, "never gated on a task" and the contact fields, but not the
original-date rule, the summary refresh for every event, the derived last-updated, lasting facts in the
body, the waiting-status meaning or the past-year view. Doc chain, small: Tessa writes, no script touched.

### CREATE

- [x] Ian's manual: a new bullet beside the #4468 loop that states the general rule, with the card case
  named as one instance of it.

### TEST

- [x] Re-read against the issue's six points: each one is in the bullet, and no store or property name
  or owner example is (the issue's out-of-scope).

### DEPLOY: feat/4684-dossier-event-updates

Ian's manual ([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md))
now states the general dossier rule rather than only its task-card case: every event becomes a dated
Update with its original date, the summary is refreshed in the same step, "last updated" derives from the
newest Update, lasting facts stay in the body, "waiting on something" means waiting on someone else, and a
dossier page shows the past year of Updates.

**Score:** 2

#### What makes this deploy extra special

A hub user no longer has to keep this rule in the hub's own rules folder: every writer of Updates,
`inbox-sweep` included, follows it from the shared manual, and the local copy can shrink to a reference.

**Score:** 3

#### Pull Request

Every dossier event becomes a dated Update; summary and last-updated follow

