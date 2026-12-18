## fix/5275-parked-filing-created-comment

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

One rule for a colleague's ticket filed already parked on its requester (#5275): the card stays in
`NeedsInfo` (the rule `asana-open-section` and the workflow's placement already follow), and the
`created:` comment takes a waiting form instead of "now in progress".

### CREATE

- [x] `asana-closed-message.ps1`: `New-LinkedCommentHtml -Waiting` gives the waiting form; `Invoke-LinkedWrites` passes it when the issue carries a NeedsInfo label
- [x] `report-issue` step 2: the parked-filing case (no move to `Filed`) and the waiting form, plain and as `html_text`
- [x] `WORKFLOW-portable.md` names the waiting form beside the quoted one
- [x] `asana-intake`: *Issue needed* + *not ready* names the result
- [x] tests in `dkj-repo-workflow-bwj.tests.ps1`: the waiting form word for word, the default unchanged, and `Test-CreatedCommentPresent` still finds it

### TEST

- [x] the new asserts sit beside the existing created-comment asserts; `ship-pr`'s gate runs the suite

### DEPLOY: fix/5275-parked-filing-created-comment

A colleague's Asana ticket filed already parked on its requester (the stage map's `NeedsInfoLabel`) now
keeps its card in `NeedsInfo`, and its `created:` comment says *"this Asana task waits on more
information"* instead of *"now in progress"* (#5275). `report-issue`, `asana-intake`, the workflow page
and `asana-closed-message`'s net all name the same form, so the card no longer claims work it is waiting
to start.

**Score:** 2

#### What makes this deploy extra special

A requester whose ticket waits on their own answer is no longer told it is in progress.

**Score:** 2

#### Pull Request

report-issue: a ticket filed parked on its requester keeps NeedsInfo, with a waiting created: comment

