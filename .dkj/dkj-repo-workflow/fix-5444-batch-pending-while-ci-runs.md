## fix/5444-batch-pending-while-ci-runs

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

Issue #5444: `Get-MergeBatchCheckStateFor` judged a merge batch red when the required aggregator
`lint-en-tests` had not registered yet and the tip was older than 600 s, while suite shards were still
running. All five batches of December 28, 2026 were judged red; four went green.

### CREATE

- [x] `merge-batch-lib.ps1` (source and plugin mirror): new pure `Get-MergeBatchCiActivity`
  (`running` / `settling` / `idle`); `Get-MergeBatchCheckStateFor` returns `pending` in the absent case
  while any GitHub Actions run on the tip is unfinished or finished within 300 s, before the age rule.

### TEST

- [x] `merge-batch-lib.tests.ps1`: eleven new asserts for `Get-MergeBatchCiActivity` (running, queued,
  settling, settle bound and parameter, foreign app, no app, no runs, unreadable JSON, missing stamp).
  77 passed on Windows PowerShell 5.1; the Linux leg runs it under pwsh.

### DEPLOY: fix/5444-batch-pending-while-ci-runs

The merge-on-green batch lap now waits while CI is still running on a batch instead of calling it red
before `lint-en-tests` registers, so a green batch certifies its members and they merge without a CI lap
each. Before, every batch was dropped and armed PRs merged one at a time, about one every 15 to 25 minutes.

**Score:** 4

#### What makes this deploy extra special

N/A: the batch sweep (`build-merge-batch.ps1`) runs only in this repo's own CI, so no consumer runs it.

**Score:** N/A

#### Pull Request

merge-on-green: a batch stays pending while its CI is still running

