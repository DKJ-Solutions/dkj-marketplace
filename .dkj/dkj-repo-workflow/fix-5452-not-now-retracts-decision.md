## fix/5452-not-now-retracts-decision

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

#5452 (inbound, measured in a store repo): `Get-ParkDecisionAnswer` cleared its answer only on a new parking
comment, so a trusted `Not now (` record (the form `github-issues-sweep-decisions` step 3 writes) after a
`Decision (` left the decision standing and `-Candidates` printed `stale-park` with the unpark lines.

### CREATE

- [x] `claim-issue-lib.ps1` (both mirrors): a trusted comment opening `Not now (` clears the answer, as a new
      parking comment does; a later `Decision (` sets it again.

### TEST

- [x] `claim-issue.tests.ps1`: decision then Not now (still parked), decision, Not now, decision (answered with
      the last one's time), and an untrusted Not now in either order withdraws nothing. 884 passed, 0 failed.

### DEPLOY: fix/5452-not-now-retracts-decision

`claim-issue -Candidates` no longer reads a withdrawn decision as an answer: a `Not now (` record posted after a
`Decision (` comment on an `awaiting-decision-*` issue keeps the issue parked, where it used to read `stale-park`
and print the lines that unpark it, handing a sweep work the owner had just withdrawn
([#5452](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5452)). A later decision unparks it again.

**Score:** 2

#### What makes this deploy extra special

A sweep no longer offers to unpark an issue whose decision was taken back; noticed only where that happened.

**Score:** 2

#### Pull Request

claim-issue -Candidates: a Not now record after a decision retracts it

