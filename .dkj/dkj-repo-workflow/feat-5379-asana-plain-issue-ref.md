## feat/5379-asana-plain-issue-ref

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

Owner decision on #5379 (option A, December 21, 2026): the workflow's own Asana messages name the
GitHub issue as plain text `owner/repo#n` instead of a github.com link, which 404s for colleagues
without repo access. The `Tracked on GitHub: <url>` first line of a card stays, because
`build-backlog-page` and `guard-asana-mirror` read it.

### CREATE

- [x] `Get-AsanaIssueFormBody -Html` (asana-task-lib.ps1): the created/waiting/closed forms carry the ref as plain text
- [x] asana-closed-message.ps1: closed, reopened, on-hold, withdrawn and created/waiting messages carry the ref as plain text
- [x] `Test-CreatedCommentPresent` recognises the plain-text ref as well as the old linked URL, so the workflow does not post a second created comment
- [x] `New-LiveMessageHtml` (live-message-rules.ps1): the "is now live" message carries the ref as plain text too
- [x] report-issue SKILL.md and WORKFLOW-portable.md describe the new shape

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: 1369/1369 asserts pass, with new asserts for no `github.com` and no `<a ` in every form, and for created-comment detection in the old form, the new form, 421-vs-42 and a lookalike repo name

### DEPLOY: feat/5379-asana-plain-issue-ref

BWJ colleagues and management reading an Asana card no longer get a link that opens a 404 (#5379).
Every workflow message (created, waiting, closed, reopened, on hold, withdrawn, live) now names the
issue as plain text `owner/repo#n`. The card's `Tracked on GitHub:` first line is unchanged, because
`build-backlog-page` and `guard-asana-mirror` read it. `asana-closed-message` recognises an earlier
created comment in both the old linked form and the new form, so it posts no duplicate.

**Score:** 3

#### What makes this deploy extra special

Nothing beyond the change itself: it removes a dead link, and adds no new behaviour.

**Score:** N/A

#### Pull Request

Asana messages show the GitHub issue as plain text, not a link
