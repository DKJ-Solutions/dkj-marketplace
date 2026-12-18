## feat/5302-bwj-asana-sweep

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

The owner's decision on #5302 settles the account, the approval, the frequency and the intake. The task is
a prompt over the two existing Asana sweeps; the robot check gains what those sweeps need.

Sibling work: #5303 moves the queue repo's setup notes into the same `robot-machine` page, and #5301
removes `robot-send`. Neither is done here.

### CREATE

- [x] `tasks/bwj-asana-sweep.md`: triage, build, report, with the run's limits in the prompt
- [x] `check-robot-machine`: two requirements added, the sweep plugins and a user-scope Asana MCP server
- [x] `place-scheduled-tasks`: a task may state its own `permission` line, because this one has to push
- [x] `robot-machine` and `scheduled-tasks` pages: the board as only intake, who may give work, the MCP setup

### TEST

- [x] `check-robot-machine.tests.ps1` and `place-scheduled-tasks.tests.ps1` pass, with new cases for both
- [x] Both scripts run on this machine: the check reports the missing Asana server, the dry run prints the schedule
- [~] A real scheduled run on the robot machine: not possible from this checkout; it follows the next release

### DEPLOY: feat/5302-bwj-asana-sweep

**The robot can take its work from the Asana board** (#5302). The new scheduled task `bwj-asana-sweep`
runs twice per workday in each BWJ store repo on the robot machine. It triages the cards assigned to the
robot's Asana account into issues, then builds the ready ones. It merges only what no customer sees, and
parks every visible result for the owner.

`check-robot-machine` now also requires the two plugins the sweeps run from and an Asana MCP server set up
on the machine itself, because a claude.ai connector does not load while an API key is set. The
`robot-machine` page names the board as the only intake and says who can give the robot work.
`place-scheduled-tasks` prints a task's own permission line where it has one.

**Score:** 3

#### What makes this deploy extra special

A colleague without a GitHub login can hand work to the robot by assigning a card, and nobody has to
forward it. To use it, place and register the task once per store repo, and set up the Asana server the
check asks for.

**Score:** 3

#### Pull Request

Robot: take work from the Asana board on a schedule (bwj-asana-sweep)

