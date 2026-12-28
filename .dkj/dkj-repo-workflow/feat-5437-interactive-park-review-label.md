## feat/5437-interactive-park-review-label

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

Home chosen: a tag-free `claim-issue <n> -Park awaiting-review-dev|awaiting-review-client -Reason ...` on the
assignee claim, the first option the #5437 parking comment named. It keeps the assignee (no sweep race, no
marker), so `-Verify` stays a tag question; the reviews sweep's `-TakeOver -Parked` is widened to the untagged,
co-owner-written branch this park leaves, or that sweep would refuse it as `foreign-author`.

### CREATE

- [x] `claim-issue-lib.ps1`: `Format-ParkComment -ParkedBy` ("Parked by @<login>: waiting on ..."); `Get-TakeOverVerdict` returns `take-untagged-parked` for an untagged foreign-authored branch under `-Parked` with `awaiting-review-dev`
- [x] `claim-issue.ps1`: review labels park without `-Tag` through `Invoke-AssigneePark` (on `already-yours`, after a fresh claim's read-back, and under `-DryRun`); the new take-over code resumes like the other untagged ones; help text
- [x] Plugin mirrors of both files kept byte-identical
- [x] Docs: claim-issue skill page, park skill page, reviews sweep, `PREVIEW-portable.md` step 2, the Asana in-progress sweep, `CONTRIBUTING-portable.md`'s review-label rule

### TEST

- [x] `claim-issue.tests.ps1`: 881 passed, 0 failed (new asserts for a reason that cannot smuggle a hidden marker, nested or not, the read-back labels the fresh park reads, for the comment lead, the tag-free refusal shape, the park function's write order and no-release, both call sites, and seven take-over verdict cases)
- [x] Live dry run on #5437: `-Park awaiting-review-dev -Reason ... -DryRun` printed the label and comment it would write, and wrote nothing

### DEPLOY: feat/5437-interactive-park-review-label

An ordinary session can now park its own branch for a look the way a sweep does:
`claim-issue <n> -Park awaiting-review-dev -Reason "<what to look at> -- <the URL>"`, without `-Tag`, adds the
review label and a dated `Parked by @<account>: waiting on ...` comment on the session's own assignee claim. Before
this only a sweep's step 5 set a review label, so a finished branch with a preview read on the tracker as one still
being built. `-TakeOver -Parked`, the reviews sweep's step, now also moves such an untagged branch when a co-owner
wrote it and the label stands. The preview handover, the park page and the Asana in-progress sweep name the step.

**Score:** 3

#### What makes this deploy extra special

A developer who parks work for the owner's look outside a sweep gets one command that makes the issue read as waiting in every list, and the owner's approval sweep can ship it whoever built it.

**Score:** 3

#### Pull Request

An interactive park for the owner's look sets awaiting-review-dev, so a waiting issue no longer reads as unstarted

