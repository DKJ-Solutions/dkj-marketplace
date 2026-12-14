## fix/5112-retry-transient-gh-in-closed-message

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

Retry a transient gh failure (HTTP 5xx or connection error) in Invoke-GhCapture with a short backoff, so one 503 no longer sends 'result follows' and a false result-owed.

### CREATE

- [x] Move `Invoke-GhCapture` out of its three copies (asana-closed-message, asana-open-section, asana-prio-label) into `scripts/lib/gh-capture-lib.ps1`, loaded through `asana-task-lib.ps1`.
- [x] Retry a transient gh failure (5xx, or a transport error) after 2, 5 and 10 seconds; a 4xx stays one attempt. `Test-GhTransientFailure` classifies, on the patterns of `Test-GhMutationTransient`.
- [x] Every caller is a read or an idempotent label write, so a retry after a 5xx that landed changes nothing.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: the classifier's verdicts (the measured 503, 502, 500, connection errors; 403, 404 and unknown text not transient), and the retry against a scripted gh (503 then success, a 503 that keeps failing, a 403). The copy-equality pins for `Invoke-GhCapture` became the loaded-not-copied check. 1277 asserts pass; `bwj-asana-move-task` and `template-selfcontained` pass too.

### DEPLOY: fix/5112-retry-transient-gh-in-closed-message

The Asana CI scripts now try a `gh` call again when GitHub answers with a server error or the
connection drops, and give up only when it keeps failing. Before this, one HTTP 503 on the comment
read told the Asana task "the result message follows" and labelled the issue `result-owed`, while the
go-live block was on the issue all along (#5112). `Invoke-GhCapture` now lives once, in
`gh-capture-lib.ps1`, instead of in three copies.

**Score:** 2

#### What makes this deploy extra special

A colleague on a store's Asana board gets the go-live block when an issue closes, instead of a promise
of a message that never comes, on the day GitHub has a hiccup.

**Score:** 2

#### Pull Request

asana-closed-message retries a transient gh failure

