## feat/5171-robot-checkout-requirement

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

Closes #5171. The robot's repos are decided (#5302: one `bwj-asana-sweep` per store repo, in its checkout), so `check-robot-machine` gains the checkout requirement.

### CREATE

- [x] `scripts/task/check-robot-machine.ps1` (and its plugin mirror): requirement 9, one verdict per store repo checkout -- a git checkout, on its trunk (origin/HEAD, else main), nothing uncommitted or untracked, both plugins installed for its path. Checkouts come from `dkj-repo-workflow-bwj`'s install records, or `-Checkout`. Git runs without the repo's hooks, nothing is fetched.
- [x] `robot-machine` page: requirement 9 in the table, and which checkouts it reads.

### TEST

- [x] `check-robot-machine.tests.ps1`: 57 passed, 0 failed -- cases 8 (each checkout fault on its own, via facts) and 9 (real reads against a temp repo: records, `-Checkout`, branch and untracked file).
- [x] Run on this machine: the three BWJ checkouts read `[OK]`, this checkout (on a branch, with changes) reads `[ERROR]`.

### DEPLOY: feat/5171-robot-checkout-requirement

`check-robot-machine` now checks each store repo checkout the robot works in: present, clean, on its trunk, with both plugins installed for its path. That was the last requirement the robot plan listed that the check did not read.

**Score:** 2

#### What makes this deploy extra special

Whoever sets up the robot machine sees in one run which store repo checkout would make the twice-daily sweep stop, instead of finding out from a sweep report.

**Score:** 2

#### Pull Request

Robot machine check: require a clean checkout of each store repo

