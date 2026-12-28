## fix/5435-open-issues-visible-to-person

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

Items 1 and 2 of #5435: the person sees their own idle issues at session start. Item 3 (interactive
parks setting `awaiting-review-dev`) is a separate subject, filed as #5437.

### CREATE

- [x] `check-open-issues.ps1` (both copies): author + assignee reads merged by number, and one
  `[STALE] #n Nd title` line per issue idle for `-StaleDays` (default 3), oldest first
- [x] `open-issues-sessioncheck.ps1`: with a `[STALE]` line, one SessionStart JSON object whose
  `systemMessage` lists up to five; without one, the plain model-only line as before
- [x] `sessioncheck-dispatch.ps1` docstring and the scripts README row follow the behaviour

### TEST

- [x] `open-issues-gate.tests.ps1` extended (merge and dedupe, threshold, order, title scrub, the hook's
  two shapes): 44 passed, 0 failed; `check-plugin-integrity.ps1`: 0 errors. The full gate runs in ship-pr.

### DEPLOY: fix/5435-open-issues-visible-to-person

The open-issues session check now reads the issues this account opened **or is assigned to**, and prints
one `[STALE]` line per issue with no activity for three days or more. When there is one, the hook shows
the person those issues (number, age, title; at most five, then a count) instead of telling only the
model. When nothing is that old, nothing is shown.

**Score:** 2

#### What makes this deploy extra special

At the start of a session you now see your own issues that have sat untouched for days, by number and
title, so they no longer stay open for a week without you knowing.

**Score:** 2

#### Pull Request

open-issues-sessioncheck: show the person their stale issues, by number, title and age

