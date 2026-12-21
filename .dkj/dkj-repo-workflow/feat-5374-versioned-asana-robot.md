## feat/5374-versioned-asana-robot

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

Step 1 of #5374's ask: fold the hand-written robot (the Desktop tasks `dkj-robot-swb`, `dkj-robot-wh`,
`dkj-robot-marketplace` on the robot machine) into versioned prompts. Step 2, placing them with
`place-scheduled-tasks -Apply`, reads the installed plugin, so it runs after the release that ships this;
the issue stays open for it and for the declared deviation each BWJ store repo's facts rule must carry.

The owners' decision on #5374 (December 21, 2026): a visible result merges on the standing permission, as a
declared deviation in each store repo's facts rule, not as a flag on the prompt. So the store prompt reads
that fact and parks a visible result where the repo does not declare it.

The hand-written prompts carry a colleague's personal e-mail address, a person's name and Asana gid, and
local paths. This repo is public, so the versioned prompts read those facts instead: the board from
`Get-AsanaProjectGid`, the account from `get_me`, the folder from the session, and the senders from a
private cloud file, `robot-senders.txt` beside the cloud secrets file (`DKJ_SECRETS_FILE`'s folder, else `%OneDrive%\.dkj\`), which syncs to a new robot machine and which no refresh touches (Maikel, December 21, 2026).

### CREATE

- [x] `tasks/bwj-asana-sweep.md` rewritten to the hand-written store robot: one card per run from `1. Todo`, claim and result comments through `asana-comment-text.ps1`, the 2-hour claim window, resume from issue/branch/PR, the sender filter, cards of another repo left alone, a visible result merged only where the repo's facts declare it. Kept from the shipped round: the review-section rejection pass (#5365), now run once when the column is empty, and no GitHub link on the card (#5372, in line with PR #5377).
- [x] `tasks/dkj-asana-robot.md` new: the dkj-marketplace variant (cards tracked on a dkj-marketplace issue only, the inbound checks, no preview, the public-repo rule, merge once every gate is green, no `-Link`).
- [x] `skills/scheduled-tasks/SKILL.md`: both rounds in the task table, the robot paragraph rewritten (one card per run, the visible-result fact, the sender file, every 15 minutes staggered).
- [x] `skills/robot-machine/SKILL.md`: the visible-result exception, the cadence, and the sender file as the second gate.

### TEST

- The schedules are the ones the hand-written tasks run on today, read from the Desktop app's
  `scheduled-tasks.json` on the robot machine: `*/15`, `4,19,34,49` and `9,24,39,54` past the hour.
- Both task files keep the frontmatter shape `place-scheduled-tasks.tests.ps1`'s shipped-folder case
  checks (name matches the file, a description without `: ` or ` #`); `ship-pr`'s suites run it.
- `place-scheduled-tasks` scans only folders under `scheduled-tasks/` (`Get-ChildItem -Directory`), so
  nothing it writes reaches the sender list, which sits in the cloud folder, outside `scheduled-tasks/`.
- `check-robot-machine` recognises a robot task by the `bwj-asana-sweep` marker or name, so the
  dkj-marketplace round is not held to the store-checkout requirement 10.

### DEPLOY: feat/5374-versioned-asana-robot

Inside this repo the robot's behaviour now has one versioned source instead of three hand-written copies
on one machine, which drifted apart and had to be edited by hand for each rule change (#5374).

**Score:** 3

#### What makes this deploy extra special

The `bwj-asana-sweep` scheduled task now works the way the robot actually runs: one card per run from
`1. Todo`, carrying a card on from where its issue, branch or pull request stands, and a new
`dkj-asana-robot` task does the same for cards tracked on a dkj-marketplace issue. A visible result merges
only in a store repo whose facts rule declares the owners' standing permission; elsewhere it is parked for
the owner. Who may hand the robot work is read from `robot-senders.txt` beside the cloud secrets file (`DKJ_SECRETS_FILE`'s folder, else `%OneDrive%\.dkj\`) on the
robot machine, and both rounds stop without it, so create that file before refreshing the placed copies
(see [the `scheduled-tasks` skill](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/SKILL.md)).

**Score:** 4

#### Pull Request

The Asana robot runs from versioned prompts: bwj-asana-sweep folds the hand-written store robot, and dkj-asana-robot serves dkj-marketplace
