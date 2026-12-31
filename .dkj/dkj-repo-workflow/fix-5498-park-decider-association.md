## fix/5498-park-decider-association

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

Issue #5498: `Get-ParkDecider` read a `Decider: @<login>` line from any commenter. Verified in the code: it had no
`authorAssociation` check, while `Get-ParkingWaitReferences` and `Get-ParkDecisionAnswer` beside it do.

### CREATE

- [x] `Get-ParkDecider` skips a comment whose association is not `OWNER`, `MEMBER` or `COLLABORATOR`
- [x] The body, which the issue left open: `gh` reports no association for an issue's own author, so the body counts
  only while no trusted comment parks the issue
- [x] From the review: a quoted `> Decider:` line names nobody, and a `[datetime]` createdAt (PowerShell 7) sorts by
  time across a year boundary. An outside author's body under a hand-set label stays open, unreachable today: #5502
- [x] The decision and review sweep pages say whose line holds

### TEST

- [x] `claim-issue.tests.ps1`: 912 passed, 0 failed, the new cases for each association and for the body included

### DEPLOY: fix/5498-park-decider-association

A `Decider:` line on a parked issue counts only when an owner, member or collaborator of the repo wrote it.

**Score:** 1

#### What makes this deploy extra special

On a public repo, anybody who could comment on a parked issue could name another decider, and the decision and
review sweeps then skipped that issue instead of putting it to the owner. Such a line is now ignored. This
prevents a failure nobody has reported yet; nothing was ever approved or merged by it.

**Score:** 1

#### Pull Request

A Decider line counts only from somebody with a hand on the repo
