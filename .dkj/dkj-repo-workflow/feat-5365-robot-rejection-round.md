## feat/5365-robot-rejection-round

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

Issue #5365. A card already built, closed and handed over for review, on which a colleague comments
that something still does not work, had no route in the robot's sweep: neither sweep read the review
column, the intake read such a card as *Already resolved*, and `guard-issue-reopen` would ask a person
during an unattended run. Maikel decided in session (December 21, 2026) that the robot reopens itself.

### CREATE

- [x] `guard-issue-reopen.ps1`: on `DKJ_ROBOT_MACHINE=1` the reopen passes with the rule as context and no permission decision
- [x] `check-robot-machine.ps1` (both copies): requirement 11, the robot marker
- [x] `asana-intake`: the *Rejection round* outcome, read from a person's comment after the issue's close
- [x] `asana-dave-todo-sweep`: step 6 reads the review column; step 2 routes a rejection round
- [x] `asana-dave-inprogress-sweep`: a reopened issue's scope is the round comment, with its own go-live block
- [x] `bwj-asana-sweep` prompt, `scheduled-tasks` table, `robot-machine` page, `WORKFLOW-portable.md` *Reopening an issue*

### TEST

- [x] `check-robot-machine.tests.ps1`: 70 passed (eleven `[OK]` lines; the missing marker is the one error)
- [x] `guard-stale-paste-block.tests.ps1`: 203 passed, the robot cases included (no decision on `1`, the ask on any other value, the marker cleared for the existing cases)

### DEPLOY: feat/5365-robot-rejection-round

Inside this repo the change is one early pass in `guard-issue-reopen.ps1`, one requirement in `check-robot-machine.ps1`, their tests, and the rejection-round procedure in three skills and the sweep's prompt.

**Score:** 2

#### What makes this deploy extra special

When a colleague comments on a card the robot already built and handed over that it still does not work, the robot's sweep now reads that comment in the review column, researches it, and reopens the card's own issue for a new round when a file in the store repo has to change. An explanation or an admin act reopens nothing, and the answer waits in the run's report. The robot machine needs `DKJ_ROBOT_MACHINE=1` for it, which `check-robot-machine` now requires (#5365).

**Score:** 3

#### Pull Request

Robot sweep: a colleague's rejection on a resolved card starts a new round
