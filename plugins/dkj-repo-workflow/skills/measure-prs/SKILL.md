---
name: measure-prs
description: >-
  A stopwatch for pull requests: time each recently merged PR from GitHub data and split its open-to-merge
  time into CI, forward laps, waiting in line and green-to-merge, with a total per phase. Run it by name
  before and after a change meant to make merging faster.
disable-model-invocation: true
argument-hint: "[-Limit <n>] [-Repo <owner/name>] [-Workflow <name>] [-Json]"
---

# measure-prs -- where a pull request's minutes go

The session Stopwatch (Admin, under Performance) splits a `ship-pr` call into its steps, but only inside a session. A pull request that the
merge-on-green sweep finishes after its session ended is invisible to it. A scratch measurement over 20
merged PRs showed that the wait for that sweep cost as much as CI itself
([#4791](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4791)). This skill reads the same story off
GitHub instead, so it covers every PR however it was merged
([#4792](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4792)). It needs only `gh`, so it works in a
private repo as well.

**This page costs no always-on tokens.** It carries `disable-model-invocation: true`, so you run it by name
(`/measure-prs`). The flag removes the page from context. It does not gate the script.

## The phases

Every minute from open to merge goes to exactly one phase, so the phases sum to the PR's total:

| phase | what it is |
|---|---|
| **CI** | a CI round on a head the author pushed: the first round, or a fix after a red one |
| **ForwardLap** | a CI round on a head that merged the trunk in after a green round: `ship-pr` step 3b's forward lap. A trunk merge before the first push or after a red round is the author's own work, and counts as CI |
| **WaitInLine** | the gap before a forward lap: already green, waiting for its turn after another PR merged |
| **GreenToMerge** | after the last completed round, until the merge: the sweep and its settle window, or a person |
| **Other** | every other gap: open before the first push, work between a red round and the fix |

A CI round runs from the run's `created_at` (the push) to its completion. Rounds are clamped so they never
overlap, and a cancelled round counts as no round.

## Run it

From the root of the consuming repo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/maintenance/measure-prs.ps1"
```

**In the source repo, run its own copy instead**: `scripts/maintenance/measure-prs.ps1`. The script carries
the source-repo guard and refuses the stale mirror there.

| parameter | what it does |
|---|---|
| `-Limit <n>` | How many of the most recently merged PRs to time. Default 20: one `gh` call for the list and two per PR, under a minute. |
| `-Repo <owner/name>` | The repo. Default: the repo's `Get-RepoName` seam, else `gh`'s own resolution. |
| `-Workflow <name>` | The CI workflow whose runs count as a round. Default `CI`. |
| `-Json` | Every timeline with its ordered segments, plus the totals, for a caller such as an Admin chart. |
| `-RepoRoot <path>` | The checkout whose `scripts/repo-config.ps1` is read for the seams. Default: `CLAUDE_PROJECT_DIR`, else the git root of the working directory. |

It writes nothing and reaches no verdict. It does dot-source the checkout's own `scripts/repo-config.ps1`
for the seams, so run it only in a repo you trust, as with every script here that reads that file. A PR whose data does not read is listed as skipped with the
reason, never left out of the totals in silence. The split is `Get-PrStopwatchTimeline` in
`scripts/lib/measure-prs-lib.ps1`, pinned by `scripts/tests/measure-prs.tests.ps1`.

## What it found on the day it was written

December 3, 2026, the last 20 merged PRs of this repo: **CI 21%, forward laps 10%, waiting in line 35%,
green to merge 34%, other 0%.** Two thirds of the time a PR spent was waiting, not testing. The issues that act on it
are #4789 (one CI round for a batch of green PRs), #4790 (the slowest shard) and #4791 (the settle window
on the ordinary path).
