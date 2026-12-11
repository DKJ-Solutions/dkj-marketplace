## feat/5080-not-planned-withdrawn-message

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

Issue #5080: a close as not planned with no `awaiting-*` label posted nothing on the linked Asana task, so
report-issue's "now in progress" comment stood uncorrected (smartwatchbanden#1875). Verified at
`Get-ClosedMessageDecision`, which returned silent for that case (#2765). The proposed "see the issue for
why" tail is dropped: not every requester can open the repo (#3004). A duplicate close stays silent.

### CREATE

- [x] `asana-closed-message.ps1`: Kind `withdrawn` in `Get-ClosedMessageDecision`, `New-WithdrawnMessage`/`-Html`, `Get-ClosedMessageIntroTail -Withdrawn`, and an `Invoke-Main` branch that stays silent for a card born after the close (`Test-CardBornAfterClose`, as #5058) and moves no card
- [x] Header comment, `WORKFLOW-portable.md`, the extension `README.md` and both `asana-closed-message.yml` header comments name the new case

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: decision (withdrawn, duplicate silent, unlinked/ambiguous silent), exact plain line, html well-formed with only "closed as not planned" bold, and end to end: posts without a move or label, silent for a card born after the close, posts on an unreadable `closed_at` -- 1208 asserts green locally

### DEPLOY: feat/5080-not-planned-withdrawn-message

`asana-closed-message` now tells the linked Asana task when its GitHub issue is closed as not planned
without an `awaiting-*` label: *"GitHub issue <ref> is **closed as not planned**: no development work will
be done for this Asana task."* Until now that close posted nothing, so the task kept report-issue's "this
Asana task is now in progress" comment for work that was withdrawn (#5080). The card is not moved, and a
card linked only after the close stays silent, because it never got that comment. A duplicate close still
posts nothing.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store, a colleague whose ticket is withdrawn as not planned now reads that on the Asana task,
instead of a card that still says the work is in progress.

**Score:** 3

#### Pull Request

asana-closed-message: tell the task when its issue is closed as not planned
