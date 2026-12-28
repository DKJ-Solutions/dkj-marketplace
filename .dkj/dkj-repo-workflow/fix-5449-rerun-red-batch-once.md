## fix/5449-rerun-red-batch-once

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

Issue #5449: three of the eight merge batches of December 28, 2026 went red on one failing suite each, and
every member then fell back to its own full CI lap. In two of them no member touched the failing suite.

### CREATE

- [x] `.github/workflows/rerun-red-batch.yml`: re-runs the failed jobs of a first-attempt red
  `merge-batch/**` push run, with the job token, no checkout and no standing secret.
- [x] `merge-batch-lib.ps1` (source and plugin mirror): a red required check is `pending` while its run is
  being re-run, or for 300 s after a failed first attempt; red after the second attempt.
- [x] `ship-pr.ps1` (source and mirror): the batch wait goes from 900 to 1800 s, so a second attempt fits.
- [x] `merge-on-green.yml`: the `batch` job gets `actions: read`, for the builder's read of the CI run.
- [x] `plugins/dkj-repo-workflow/scripts/README.md`, Sylvester's lens and the `merge-on-green.yml` timeout comment follow.

### TEST

- [x] `merge-batch-lib.tests.ps1`: the run id off the red check, every rerun verdict, the reader against a
  stubbed `gh`, and the workflow's guards.
- [x] The workflow, runner and pin suites and the lint pass. The re-run itself cannot be proved before the
  merge: a `workflow_run` workflow runs only from the default branch. Its first live proof is the first
  red batch after it.

### DEPLOY: fix/5449-rerun-red-batch-once

A merge batch that goes red now gets its failed jobs re-run once before it is given up, so a suite that
flakes once no longer sends up to eight armed PRs back to a full CI run each. A batch red for a real reason is still
refused, one partial CI run later.

**Score:** 3

#### What makes this deploy extra special

N/A: merge batches are built only in this repo's own CI, so no consumer runs this path.

**Score:** N/A

#### Pull Request

merge-on-green: a red batch gets its failed jobs re-run once before it is given up
