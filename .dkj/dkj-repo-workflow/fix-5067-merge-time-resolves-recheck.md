## fix/5067-merge-time-resolves-recheck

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

#5067's reason, verified against merge-on-green run 48781955863: open-pr's resolves gate ran at 12:26:40,
#5058 gained its Asana marker at 12:33 during a 10-minute forward lap, and the merge at 12:37:48 closed it
through `Closes #5058` with nothing re-checking. The repair is not a check in `bwj-label-backstop` (a card
linked on the issue fires no PR event, so it would not re-run either) but a re-check in `ship-pr` right
before the merge, which every merge path runs: a session's ship, merge-on-green, and every consumer's.

### CREATE

- [x] `pr-issues-lib.ps1`: pure `Get-MergeTimeResolvesVerdict`, composing the gate's own record and resolves-exempt verdicts over one PR body (Sylvester)
- [x] `ship-pr.ps1`: re-reads the PR body and the closing issues after the DEPLOY lock; a finding refuses the merge and disarms, an unreadable read warns and proceeds (Sylvester)
- [x] Both twins (`scripts/` and the plugin mirror) byte-identical

### TEST

- [x] `pr-issues.tests.ps1`: six asserts for the verdict (Asana marker, unmarked, backticked keyword, record label, no matchers, unread issue); suite green, 1252 asserts
- [x] Code review (Victor) on the diff: no correctness bug. One finding was taken: the disarm moved ahead of the `Write-Error`, which `'Stop'` makes terminating. The same pre-existing pattern at three older refusals is #5070.

### DEPLOY: fix/5067-merge-time-resolves-recheck

`ship-pr` now repeats the resolves gate's record and resolves-exempt checks against the PR body as it
stands at the merge, not only when `open-pr` ran. An issue that gained an Asana task link (or the record
label) while the ship waited for CI is no longer closed by a `Closes #<n>` already in the body: the merge
is refused and disarmed, and the message says to strip the line and close the issue after the go-live
block (#5067).

**Score:** 2

#### What makes this deploy extra special

The check sits where every merge path passes, so the backstop route of `bwj-label-backstop` and a
consumer store whose card is linked mid-ship are covered by one repair.

**Score:** 1

#### Pull Request

ship-pr re-checks the resolves gate against the PR body right before the merge

