## docs/5088-placement-writes-action-log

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

Inbound #5088, verified as still standing: Ian's manual had no rule that a placement writes its own
Logbook entry (only a new task card did, #4982), and none that an analysis of a log is also placed in
the dossiers in its `About`. Both rules go into Ian's manual beside the task-card rule; the analysts'
shared hand-off block (`lifehub-placement-boundary.md`) stays as it is, because placing is Ian's craft
and the issue's acceptance allows the manual alone.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): two new rules after *Creating a task card writes a
  Logbook entry* -- *A placement writes its own action log* (with one log per piece of work) and *An
  analysis of a log also lands in its subject*.

### TEST

- [x] Doc-only change; the rules cross-reference existing rule titles (*Every Update names its subject
  in `About`*, *A log leaves a trail line in its subject*), checked to exist verbatim. The gates run in
  `ship-pr`.

### DEPLOY: docs/5088-placement-writes-action-log

Ian's manual gains two Logbook rules for a life hub (#5088). **A placement writes its own action log**:
every change a session makes in the hub (placing or extending an analysis, research or a brainstorm,
or changing a skill setting) writes an action Logbook entry in the same turn, with the changed notes
(or a closed hub issue) in `About` and a trail line in each, and later additions to the same work in
the same session extend that one log. **An analysis of a log also lands in its subject**: the result
is placed as its own section in each dossier in the analysed entry's `About`, not only in the entry.

**Score:** 3

#### What makes this deploy extra special

A hub owner no longer has to ask whether a placement was logged, or ask for an analysis to be put in
the dossier of the event it explains: both now happen as part of the placement.

**Score:** 3

#### Pull Request

Ian's manual: a placement writes its own action log, and an analysis of a log lands in its subject

