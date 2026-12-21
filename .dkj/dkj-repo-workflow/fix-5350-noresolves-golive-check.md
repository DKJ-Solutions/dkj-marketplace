## fix/5350-noresolves-golive-check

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

#5350, decided by Maikel on 2026-12-21: option 1 plus the receipt change. Core `ship-pr` loads the
extension's own go-live predicate when the repo enables `dkj-repo-workflow-bwj`, so a run with no plugin
hook (a robot task in another folder, a terminal, CI) is held to the #5122 rule too. The hook stays as the
early warning and now asks the same function.

Judgement calls: the hold fails open with a warning where it cannot read (as the hook does; the
asana-closed-message workflow is the backstop). Only the merged ending carries the receipt hold, because a
`-HandOff` ending is not a merge yet and its armed PR has already passed step 0e.

### CREATE

- [x] `asana-task-lib.ps1`: `Get-NoResolvesMergeHold`, the one predicate for the #5122 rule; `guard-stale-paste-block.ps1` calls it, messages unchanged
- [x] `no-resolves-hold-lib.ps1` (core, mirrored): branch number, bwj-enabled test, extension lib lookup in both layouts, the hold orchestration, the receipt reason
- [x] `ship-pr.ps1` (both mirrors, identical): step 0e refuses a holding `-NoResolves` ship before anything opens; the merged receipt says `Do not clear:` while the branch's issue is still open
- [x] Mirror registered in `shared-scripts-lib.ps1`, row in the scripts README

### TEST

- [x] `no-resolves-hold.tests.ps1` (new, 48 pass); `guard-stale-paste-block` 197, `dkj-repo-workflow-bwj` 1322, `shared-scripts` 1475, `closeout-lib` 133, `trusted-tree-seam` 61 and `ship-pr-trusted-root` 31 pass; script contract and plugin integrity 0 errors
- [x] Diff read by the claimant: step 0e runs after `$repoRoot`, `$branch` and native-capture are defined; no `gh` call where bwj is off

### DEPLOY: fix/5350-noresolves-golive-check

Inside this repo: one new mirrored core lib, a predicate lifted out of the hook into the extension lib, step 0e and a receipt reason in `ship-pr`, and a new suite.

**Score:** 2

#### What makes this deploy extra special

A `ship-pr -NoResolves` run in a repo that enables `dkj-repo-workflow-bwj` now refuses to merge while the Asana-linked issue its branch is cut for has no go-live block for this round, even when no plugin hook is loaded: a robot task started in another folder, a terminal or CI used to merge it unchecked and leave the colleague's card without a closed message. And when a `-NoResolves` merge leaves that issue open, the receipt says `Do not clear: #<n> is still open` instead of `Session can be cleared` (#5350).

**Score:** 3

#### Pull Request

ship-pr holds a -NoResolves merge to the Asana-linked issue's go-live block itself, and says when the issue stays open

