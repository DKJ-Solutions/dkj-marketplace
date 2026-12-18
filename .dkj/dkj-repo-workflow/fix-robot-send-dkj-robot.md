## fix/robot-send-dkj-robot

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

### CREATE

- [x] Every `DKJ-Solutions/robot-queue` in the robot-send skill and its pending changelog entry now reads `DKJ-Solutions/dkj-robot`

### TEST

- [x] No `robot-queue` left in the tree (grep), and `gh api repos/DKJ-Solutions/dkj-robot` answers

### DEPLOY: fix/robot-send-dkj-robot

The robot's queue repo was renamed from `robot-queue` to `dkj-robot`, so `/robot-send` now files and
reads its issues there by the new name instead of leaning on GitHub's rename redirect.

**Score:** 2

#### What makes this deploy extra special

The skill is repo-local to this checkout and reaches no subscriber.

**Score:** N/A

#### Pull Request

robot-send names the queue repo by its new name, dkj-robot

