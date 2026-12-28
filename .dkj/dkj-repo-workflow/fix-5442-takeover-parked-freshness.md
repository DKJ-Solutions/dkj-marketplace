## fix/5442-takeover-parked-freshness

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

#5442 (from the security review of #5437): `-TakeOver -Parked` trusted `awaiting-review-dev` alone, so a builder
who parked, then resumed and pushed with the label still on, could have the branch taken over. Reading of
"resumed" agreed on the issue: a commit on origin newer than the latest review-park comment.

A forged `Parked by ...` comment can only make a park look fresh, i.e. return the pre-#5442 behaviour; setting the
review label itself already needs triage access. Accepted, not built against.

### CREATE

- [x] `claim-issue-lib.ps1` (both mirrors): `Get-LatestParkCommentTime`, `Get-ParkFreshnessVerdict` (`fresh` /
      `resumed` / `unknown`, 120 s clock-skew grace), `ConvertTo-UtcInstant`, `Format-AgeText`.
- [x] `claim-issue.ps1` (both mirrors): on the held co-owner take and `take-untagged-parked`, fetch the branch and
      read its head's committer time; `resumed` refuses before any marker is removed (and under `-DryRun`), `fresh`
      prints both ages on the `[take-over]` line, `unknown` proceeds as before with a line naming why.
- [x] `.PARAMETER Parked` help, and the `claim-issue` and `github-issues-sweep-reviews` skill pages, say so.

### TEST

- [x] `claim-issue.tests.ps1`: verdict cases (fresh, resumed, exactly at and just past the grace, custom grace,
      each input missing or unparseable, string vs DateTime) and the park-comment picker; 894 passed, 0 failed
      locally. The `-TakeOver` block itself was not run against a live issue.
- [x] `native-capture.tests.ps1`: the gate's audit counted the new `-Utf8` commit-time read as a bounded site; audited
      and the pinned total moved 159 -> 160 with its line (an unread capture reads as `unknown`, never a verdict).

### DEPLOY: fix/5442-takeover-parked-freshness

`claim-issue -Tag -TakeOver -Parked` (the step `github-issues-sweep-reviews` runs) no longer trusts a review label
alone: where the branch on origin carries a commit newer than the latest review-park comment, the builder came back
after parking, and the take-over is refused with both ages named
([#5442](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5442)). Otherwise the `[take-over]` line prints the
park's age and the last commit's; where either cannot be read, the label is trusted as before and a line says why.

**Score:** 2

#### What makes this deploy extra special

A review sweep can no longer take over a colleague's branch they had quietly resumed; noticed only on the day it
refuses.

**Score:** 2

#### Pull Request

claim-issue -TakeOver -Parked refuses a branch pushed after its review park

