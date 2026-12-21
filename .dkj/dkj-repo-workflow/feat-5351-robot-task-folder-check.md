## feat/5351-robot-task-folder-check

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

Route 1 of #5351: `check-robot-machine` reads the desktop app's Code-tab task registry and requires each
enabled `bwj-asana-sweep` task to run in a store repo checkout it already judges. The robot-only measurement
the parking comment asked for (which folder field a task fills) is not needed: the check reads both
candidates (`cwd`, then `userSelectedFolders`), and a scratch folder in either fails the same way. Route 2
(a hook marker the write paths read) is left out. The issue asks for one route or both, and route 2 still
needs measurements on the robot.

### CREATE

- [x] `scripts/task/check-robot-machine.ps1` (and its plugin mirror): requirement 10, `robot-task`, reading
  `claude-code-sessions\<account>\<org>\scheduled-tasks.json` (MSIX and non-MSIX roots), finding robot tasks by
  the placed marker or the name, judging each folder against the checkouts of requirement 9.
- [x] `scripts/tests/check-robot-machine.tests.ps1`: cases 10 (facts: no folder, a foreign folder, casing and
  slashes, an unread registry, no task) and 11 (a real registry read in a temporary `LOCALAPPDATA`).
- [x] `robot-machine` skill page: requirement 10 in the table, the read-only paragraph, and setup step 2.

### TEST

- [x] Review: Victor found no correctness bug; Sebastian found nothing blocking. Taken from both: a network
  (UNC) prompt path is never opened and only the prompt file's last 512 bytes are read, the `[OK]` wording no
  longer implies the checkout passed, and Case 11 now covers `cwd` winning over `userSelectedFolders`, an
  entry without `enabled`, and a UNC path.
- [x] `check-robot-machine.tests.ps1`: 68 passed, 0 failed.
- [x] If a real entry turns out to hold its folder in neither field, every robot task reports `no folder`:
  a loud false alarm, never a silent pass.
- [x] A real run on a non-robot machine found its (empty) registry and printed the `[INFO]` for no robot task.

### DEPLOY: feat/5351-robot-task-folder-check

Inside this repo the change is one new requirement in `check-robot-machine.ps1`, its tests and the
`robot-machine` page.

**Score:** 2

#### What makes this deploy extra special

A robot task registered without a folder ran with none of the plugins' guards, and every check passed.
`check-robot-machine` now reads the desktop app's task registry and reports each `bwj-asana-sweep` task
whose folder is not a store repo checkout as an `[ERROR]`, so whoever sets up or swaps the robot sees it
before an unguarded run happens (#5351).

**Score:** 3

#### Pull Request

check-robot-machine reads the robot's scheduled tasks and their folder

