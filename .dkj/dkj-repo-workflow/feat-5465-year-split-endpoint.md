## feat/5465-year-split-endpoint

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

Issue #5465: a folder whose only subfolders are year folders is an endpoint, in Ian's manual and in `vault-check`.

### CREATE

- [x] `check-links.ps1`: a year split is one endpoint and covers every folder below it
- [x] Ian's manual and the `vault-check` page state the rule, and the manual's fixed-fact passage excludes endpoints

### TEST

- [x] `vault-check.tests.ps1` run alone: 74 passed, 0 failed, with four new asserts for the year split, a month folder below it, a mixed folder and a five-digit name

### DEPLOY: feat/5465-year-split-endpoint

A folder split only into year folders is now an endpoint in Ian's manual, so it collapses in the file explorer together
with its year folders. `vault-check` agrees: it asks one view and one snippet line for the folder itself and nothing for
the year folders below it, and a snippet line that does name a year folder is not called stale (#5465).

**Score:** 2

#### What makes this deploy extra special

A vault with a log, transactions or a changelog per year gets one rule for all of them, and a new year needs no new
snippet line or view.

**Score:** 2

#### Pull Request

Ian: a folder split only into year folders collapses like an endpoint
