## feat/5481-robot-watch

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

Step 1 of #5481 alone, as the owner decided on the issue (2026-12-29): the watcher on the robot machine. Steps 2 (the
skill for colleagues) and 3 (the pilot) are not released, so the issue stays open.

Two things the plan did not name, decided while building:

- **One round is started for one named card.** A round takes one card per run, so a watcher that did not name it could
  not know which card was judged, and a skipped card would start a paid session every minute.
- **The watcher reads the review section too.** The 15-minute rounds do (#5365), and it replaces them.

### CREATE

- [x] `robot-watch.ps1` and `robot-watch-rules.ps1` in dkj-repo-workflow-bwj: one tick, `-DryRun`, `-Status`,
  `-Install`, `-Uninstall`.
- [x] The `robot-watch` skill page; `robot-machine` and `scheduled-tasks` say it replaces the 15-minute tasks.
- [x] Code review and security review, repaired: a checkout's config is loaded only when git says it is what origin
  holds; caps of 24 rounds a day and 5 per card; a round that was denied what it needed counts as failed; activity no
  longer shortens the retry wait; three failures in one store pass an untracked card to the next.
- [~] Reading stories on an interval as well: withdrawn. Asana's API reference says a story created on a task, a
  comment's included, changes `modified_at`.

### TEST

- [x] `bwj-robot-watch.tests.ps1`: 96 passed, with no network, no claude and no Task Scheduler.
- [x] `dkj-repo-workflow-bwj.tests.ps1`: all 1426 asserts passed.
- [~] A real `claude -p` round, live Asana replies and the registered Windows task: not run here. They need the robot
  machine, and are listed on #5481 as what to check when it is switched on.

### DEPLOY: feat/5481-robot-watch

`robot-watch` in dkj-repo-workflow-bwj: a Windows task on the robot machine reads the Asana board every minute and
starts one capped `claude -p` round for one card. An empty board starts no session. Nothing runs until somebody
installs it with `-Install` (#5481, step 1).

**Score:** 3

#### What makes this deploy extra special

The robot can start on a card within about a minute of the hand-over, without anybody touching the robot machine, and an
idle board costs no tokens. It is off until you install it: disable the 15-minute robot tasks first, add
`ASANA_ROBOT_PAT`, and review the sender list and the allow rules. A real round has not been tested yet, so start with
`-DryRun`.

**Score:** 3

#### Pull Request

A watcher starts the robot's round within a minute of a card being handed over

