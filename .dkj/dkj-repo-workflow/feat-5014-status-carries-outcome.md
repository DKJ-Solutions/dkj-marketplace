## feat/5014-status-carries-outcome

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

Inbound #5014: a consumer hub bridged a status-only close by pointing `Reason property` at the status
key, which works only because the skill writes the status first. Make the reason property optional, with
one closed value per outcome, and confirm the open check reads the open value.

### CREATE

- [x] `obsidian-issues-sweep` step 0: the reason property is optional; `Closed value fixed`, `Closed
  value not planned`, `Closed value duplicate`, falling back to `Closed value`; open is read as status
  equals the open value (steps 1 and 2 already read it that way, confirmed).
- [x] Step 3: without a reason property only the status is written, and the closing line and Logbook
  note still say why.
- [x] `obsidian-issues-sweep-decisions`: *Drop it* takes the *not planned* closed value without a reason
  property.

### TEST

- [x] Doc-only change to two skill pages; the gates in `ship-pr` cover integrity and links.

### DEPLOY: feat/5014-status-carries-outcome

`obsidian-issues-sweep` can close an issue with a status that carries the outcome and no reason
property (#5014): the settings name one closed value per outcome (`Closed value fixed`, `Closed value
not planned`, `Closed value duplicate`), and the sweep writes only the status. Whether an issue is open
is read as its status equalling the open value, so any number of closed values works.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who wants the status to read `Open`, `Done` or `Not planned`, the way GitHub shows it,
drops the reason property from the sweep's settings and names a closed value per outcome instead.

**Score:** 2

#### Pull Request

obsidian-issues-sweep: close with a status that carries the outcome

