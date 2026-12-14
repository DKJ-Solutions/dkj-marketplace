## fix/5122-noresolves-ship-needs-golive-block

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
### PLAN

#5108 shipped with `-NoResolves`, merged with no go-live block and stayed open, so the next session opened
on `closed-message-sessioncheck`'s `[ERROR]`. #3945 only added that detection. This branch closes both
ends: a guard before the merge, and an automatic close after it.

### CREATE

- [x] `guard-stale-paste-block`: a `ship-pr -NoResolves` run that can merge reads the issue its branch is cut for and refuses while it is open, links an Asana task and has no block for this round
- [x] `Get-ShipPrInvocation` reports `Merges`; `Read-AsanaIssueBlockState` reads the issue's `state`
- [x] `asana-closed-message`: a `merged` event and a `close-after-merge` job on `pull_request: closed`, which closes that issue and posts the closed message in the same run
- [x] the template and this repo's placed copy, identical apart from the pin; a pin from before #5122 skips the job with a notice
- [x] the hand-close wording in `WORKFLOW-portable.md`, the `golive-block` skill, `ship-pr` and `open-pr`

### TEST

- [x] `guard-stale-paste-block.tests.ps1`: 189 asserts, the new parser flag and seven hook cases on a temp repo per branch
- [x] `dkj-repo-workflow-bwj.tests.ps1`: 1297 asserts, the merged run's pure functions and the workflow's new trigger and permission
- [x] `closed-message-sessioncheck.tests.ps1` (110) and `template-selfcontained.tests.ps1` (21) unchanged and green
- [x] `check-plugin-integrity.ps1`: 0 errors

### DEPLOY: fix/5122-noresolves-ship-needs-golive-block

An Asana-linked issue that ships with `-NoResolves` can no longer merge without its go-live block, and it
no longer stays open after the merge (#5122). `guard-stale-paste-block` refuses a `ship-pr -NoResolves` run
that can merge while the issue its branch is cut for has no block for this round, and names the way through:
open the PR, post the block, ship again. After the merge, the `asana-closed-message` workflow's new
`close-after-merge` job closes the issue as completed and posts the closed message itself. It leaves the
issue open where another open pull request is still cut for it or no trusted block is on it, and the
session check still names it then. A store takes the close by moving its scripts pin to this release and
taking the template again.

**Score:** 2

#### What makes this deploy extra special

The colleague who asked for the work hears the result on their Asana task the moment it merges, instead of
whenever a developer notices the issue was left open.

**Score:** 2

#### Pull Request

A -NoResolves ship of an Asana-linked issue needs its go-live block, and the merge closes it
