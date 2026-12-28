## feat/asana-github-ref-parenthesized-link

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

Maikel asked (December 28, 2026) for parentheses around the GitHub reference in every Asana automation
message, and first for a clickable link. #5379 removed those links because colleagues without GitHub access
get a 404, and the card's own `Tracked on GitHub: <url>` first line already gives a developer the link, so
the reference stays plain text, now in parentheses.

### CREATE

- [x] `asana-task-lib.ps1` (`Get-AsanaIssueFormBody`), `asana-closed-message.ps1` (closed, reopened, on-hold/cancelled, withdrawn, created) and `live-message-rules.ps1` (live): `GitHub issue (<owner>/<repo>#<n>) is ...`, plain and html
- [x] The go-live block's closed line on the GitHub issue keeps its markdown link: it is read on GitHub, and the Asana message composes its own intro
- [x] `WORKFLOW-portable.md`, `report-issue` and `notify-live` skill pages quote the new form

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1` asserts moved to the new form, plus: the created comment carries the parentheses, and a created comment in the bare-ref form posted before this change is still found, so no task gets a second one -- 1389 asserts green
- [x] `guard-stale-paste-block` and `no-resolves-hold` suites green
- [x] After merging `main`: the code page 850 assert that #5460 added there moved to the new form too (it was the red `suites (1)`), and the usage example in `asana-comment-text.ps1` -- 1399 asserts green

### DEPLOY: feat/asana-github-ref-parenthesized-link

Every Asana message the BWJ workflow posts (created, waiting, closed, reopened, on hold, withdrawn, live) now
shows the GitHub reference in parentheses, `GitHub issue (owner/repo#n) is ...`, so the reference reads apart
from the sentence around it. It stays plain text, not a link (#5379), and a created comment in the earlier
form is still recognised, so no task gets a second one.

**Score:** 2

#### What makes this deploy extra special

A colleague reading an Asana task sees the issue reference set apart in parentheses; nothing else changes for them.

**Score:** 1

#### Pull Request

Asana automation messages show the GitHub reference in parentheses
