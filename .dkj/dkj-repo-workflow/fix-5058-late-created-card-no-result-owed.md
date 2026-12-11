## fix/5058-late-created-card-no-result-owed

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

#5058: a session created a NEW Asana card for an already-closed issue (#5046) and added the marker; the
#4480 edit gate handed it to `asana-closed-message` as the close it missed, which promised "the result
follows" and labelled the issue `result-owed`. Of the issue's two proposed repairs, the script-side one
is built: it holds on every route a late card can arrive by, and leaves the #4480 late-LINK case (a task
that existed before the close) unchanged.

### CREATE

- [x] `asana-closed-message.ps1`: on a completed close with no block, read the issue's `closed_at` and the
  task's `created_at`; a card created after the close gets no message, no `result-owed` label and no move
  (`Test-CardBornAfterClose`, pure). A failed read of either posts as before, logged.
- [x] The template's `edited` comment and `report-issue`'s closed-issue list say so.

### TEST

- [x] Five asserts on `Test-CardBornAfterClose` in `dkj-repo-workflow-bwj.tests.ps1` (after, before,
  equal, empty, unparsable); the suite ran green standalone (1172 asserts). Diff read back by the sweep.

### DEPLOY: fix/5058-late-created-card-no-result-owed

An Asana card created for an issue that had already closed no longer gets "the result message follows"
and no longer labels the issue `result-owed`: `asana-closed-message` compares the task's creation time
with the issue's close and posts nothing for a card born after the work. A colleague's task linked after
the close still gets the close's message (#5058).

**Score:** 2

#### What makes this deploy extra special

It stops a false `[ERROR]` from `closed-message-sessioncheck` that otherwise repeats at every session
start until someone writes a result message nobody was waiting for.

**Score:** 2

#### Pull Request

A card created after the issue closed gets no 'result follows' and no result-owed label

