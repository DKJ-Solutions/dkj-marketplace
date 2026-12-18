## fix/5299-no-release-repo-clears-pull-external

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

### CREATE

- [x] `scripts/task/claim-issue.ps1` (and its plugin mirror): a `norelease` read asks the upstream repo's
  release list, and an `awaiting-pull-external` blocker that has landed in a repo with no releases is no
  longer pending, so `-Candidates` prints `stale-park` instead of `relabel`.
- [x] `scripts/tests/claim-issue.tests.ps1`: four asserts pin the list read, the empty-list answer, the
  not-pending rule and the order (asked only after the blocker landed).

### TEST

- [x] `claim-issue.tests.ps1`: 840 passed, 0 failed.
- [x] Live: `gh api repos/DKJ-Solutions/dkj-robot-bwj/releases?per_page=1 --jq length` answers `0`, and
  this repo's answers `1`, the two cases the read tells apart.

### DEPLOY: fix/5299-no-release-repo-clears-pull-external

`github-issues-sweep` no longer parks a workable issue on a release that will never come. When an
`awaiting-pull-external` issue's upstream pull request has merged in a repo that publishes no releases,
`claim-issue -Candidates` now reads the wait as over (`stale-park`) instead of telling the sweep to move
it to `awaiting-release-external`. Before, such an issue stayed skipped by every sweep after the move.

**Score:** 2

#### What makes this deploy extra special

A consumer whose issues wait on a repo without releases sees those issues come back as workable after the
merge, instead of staying parked until somebody notices.

**Score:** 2

#### Pull Request

claim-issue -Candidates: a merged upstream PR in a repo with no releases clears awaiting-pull-external

