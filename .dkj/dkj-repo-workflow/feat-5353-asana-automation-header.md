## feat/5353-asana-automation-header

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

Step 1 of #5353: give the Asana automation header one source. Step 2 (the robot's claim and result
comments in `bwj-asana-sweep`, and the skip logic that recognises them) stays on the issue.

### CREATE

- [x] `Get-AsanaAutomationHeader` in `asana-task-lib.ps1`, the one source of the header
- [x] `Get-ClosedMessageHeader` delegates to it; `golive-block-rules.ps1` loads the lib and uses it
- [x] `scripts/task/asana-comment-text.ps1` prints a whole comment (plain or `-Html`), header included
- [x] `report-issue` composes its three Asana comments with that script instead of typing the header

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: 8 new asserts (the header with and without assignees, the closed
  message and the go-live block equal it, the script's plain and html output); 1329 passed

### DEPLOY: feat/5353-asana-automation-header

The Asana automation header (`— Claude Code automation 🤖`) now has one source,
`Get-AsanaAutomationHeader` in [`asana-task-lib.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/lib/asana-task-lib.ps1).
Until now the closed message and the go-live block each composed it themselves, and `report-issue` had the
session type it out. A session now builds a comment with
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
and passes the result to the Asana MCP unchanged (#5353, step 1). The comments read the same as before.
Within this repo it is housekeeping that keeps the copies from drifting apart.

**Score:** 2

#### What makes this deploy extra special

Nothing a colleague on the board will notice. Every Asana comment reads byte for byte as it did before.

**Score:** N/A

#### Pull Request

One source for the Asana automation header

