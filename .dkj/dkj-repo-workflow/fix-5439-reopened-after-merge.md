## fix/5439-reopened-after-merge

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

Inbound #5439, verified: `Get-OpenAfterMergeFindings` (finding 5, #3945) reads the merged PR, its window and the open branches, and never the issue's timeline, so a reopen after the merge reads as a forgotten close.

### CREATE

- [x] `closed-message-sessioncheck.ps1`: `Get-LastReopenedAt` reads each finding-5 candidate's last `reopened` event (one `gh api .../events --paginate --jq '.[]'` per candidate, filtered in PowerShell so no `|` or `"` reaches native argv); a reopen after the merge, or a timeline that could not be read, leaves the finding out. The fixture takes an optional `reopened` map, defaulted empty so no fixture calls gh.
- [x] Header doc for finding 5 and `-PullDataOverride` updated.

### TEST

- [x] `closed-message-sessioncheck.tests.ps1`: three new cases (reopened after the merge is silent, reopened before it is still reported, an unparseable stamp is silent); the live-gh stand-in answers `api` with no events, so the existing live-path assert still reports #1126. Suite green, 125 pass.
- [x] Live read measured against the reported case: xoxowildhearts#717 answers 2026-12-28T09:38:00Z, the reopen the report names; an issue never reopened answers MinValue.

### DEPLOY: fix/5439-reopened-after-merge

The store session check's finding 5 now reads an Asana-linked issue's timeline before calling it a forgotten close. An issue reopened after its `-NoResolves` PR merged is in a new round and is no longer reported. A timeline it cannot read leaves the finding out too, because that finding carries the auto-repair tail and closes an issue.

**Score:** 2

#### What makes this deploy extra special

A store issue reopened for a rejection round is no longer flagged at session start as one to close. Before, a session following that line would have closed it as completed and told the requester their rejected work was back in review.

**Score:** 3

#### Pull Request

closed-message-sessioncheck: an issue reopened after its -NoResolves PR merged is not reported as 'close it'
