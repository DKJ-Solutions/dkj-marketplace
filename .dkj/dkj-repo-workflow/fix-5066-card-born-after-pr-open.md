## fix/5066-card-born-after-pr-open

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

#5066: #5060's born-after-close check (#5058) compares the Asana card's `created_at` with the issue's
`closed_at` only. #5058's own card was created four minutes BEFORE the merge closed the issue, but
twenty minutes AFTER the closing PR #5060 opened, so it was still told "the result follows" and the
issue was labelled `result-owed`. The boundary #5058 meant is "born after the work was done", and the
opening of the merged pull request that closes the issue marks it.

The repair reads that opening from the issue timeline's `cross-referenced` events (a merged same-repo
pull request whose body carries a closing keyword against the issue). That endpoint sits under the
`issues` scope the workflow already holds, so no permission widens. The `bwj`-label time the issue
also proposed was declined, because a session that labels at filing creates its card right after, and
that card would read as late. A failed read judges on `closed_at` alone, as before.

### CREATE

- [x] `asana-closed-message.ps1`: `Test-CardBornAfterClose` takes an optional `-PullOpenedAt`; new
  `Get-ClosingPullOpenedAt` (pure), `Get-IssueTimelineApiArgs`, `Read-ClosingPullOpenedAt`, and inlined
  copies of the closing keyword set and the code-span stripping (the job's sparse checkout does not
  fetch `pr-issues-lib.ps1`). `Invoke-Main` reads the closing PR's opening on a no-block close; a failed
  read is logged and judged on the close alone. The skip log names the boundary passed.
- [x] The template's #5058 sentence and both workflow copies' permissions comment name the timeline read
  (no permission value or pin changed); `report-issue`'s #5058 bullet covers the PR boundary.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: the pure parse (earliest closing PR; unmerged, keyword-less,
  backticked, other-repo, plain-issue and other-number sources ignored; an issue URL counts; non-JSON
  throws), the widened born-after test, the args builder, and parity of the inlined keyword set with
  `Get-PrClosingKeywords`. The suite passes (1194 asserts).
- [x] Measured live on #5058: the exact `--jq` through `gh` returns PR #5060, opened
  2026-12-11T12:12:07Z, and a card created at 12:33 now judges as born after the work, while one
  from 12:00 still owes its result. (Windows PowerShell 5.1 splits a native argument with embedded
  quotes, so the read only runs under the runner's `pwsh`, like the existing reopen filter.)

### DEPLOY: fix/5066-card-born-after-pr-open

An Asana card created while the pull request that closes its issue was already open no longer gets
"the result message follows" and the `result-owed` label when that pull request merges (#5066). #5058
skipped only a card created after the close. The `bwj` backstop route makes a card made between PR open
and merge the common case, and #5058's own card was one. `asana-closed-message` now also reads, from the
issue timeline under the `issues` scope it already holds, when the earliest merged same-repo pull
request with a closing keyword against the issue was opened. A card created after that counts as born
after the work. A failed timeline read suppresses nothing.

This changes nothing for a card filed before its work, which is the normal route.

**Score:** 2

#### What makes this deploy extra special

Prevents a failure that has happened once (#5058's card): a BWJ colleague's card announced "in
progress" and then promised a result for work that was already finished, and that promise never comes.

**Score:** 1

#### Pull Request

asana-closed-message: a card created after the closing PR opened owes no result

