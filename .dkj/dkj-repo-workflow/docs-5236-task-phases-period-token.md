## docs/5236-task-phases-period-token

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

A skill page, so the full doc chain rather than the small-change lane: Tessa writes, Edith and
Sebastian review the diff. No script sits behind `task-phases`; the procedure is the page.

### CREATE

- [x] `task-phases` step 0: the optional period tokens setting (a quarter pattern and a month list)
- [x] `task-phases` step 3 item 2: a period token in the title moves with the interval, read from the new deadline; absent the setting only a year moves, as before

### TEST

- [x] Copy edit (Edith) and security look (Sebastian) on the diff; the gates run in ship-pr.

### DEPLOY: docs/5236-task-phases-period-token

`task-phases` now moves a quarter or month in a recurring card's title along with its interval (#5236).
Where the hub's settings name period tokens (a quarter pattern such as `Q<n>`, a month list such as
`JAN … DEC`), the copy of `… Q1 2027` becomes `… Q2 2027` and the copy of `… DEC 2026` becomes
`… JAN 2027`, read from the new deadline. Without the setting only a year moves, as before.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who names monthly or quarterly cards by their period gets copies with the next period
in the title, instead of a duplicate title or the wrong month, once they add the setting.
**Score:** 2

#### Pull Request

task-phases: a copy's title moves its quarter or month along with the interval

