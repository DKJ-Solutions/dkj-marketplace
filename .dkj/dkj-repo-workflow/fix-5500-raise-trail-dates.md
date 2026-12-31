## fix/5500-raise-trail-dates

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

Issue #5500: `-Raise` reads no date from a trail line in a callout or with a bold date, so it orders by file name.

### CREATE

- [x] Read the date behind a callout prefix and bold markup in `Get-TensionInfo`
- [x] Print one `undated:` line naming pages whose trail lines yield no date
- [x] Describe both in the skill page and the script help

### TEST

- [x] Callout and bold trail, unread date format, and no-trail cases added to `obsidian-mine-audit.tests.ps1`; suite green

### DEPLOY: fix/5500-raise-trail-dates

`audit-mine.ps1 -Raise` reads trail dates inside a callout and in bold, and says when it could read none.

**Score:** 1

#### What makes this deploy extra special

On a life hub whose log trail sits in a callout or has bold dates, raising a page picked the page to drop by
its file name instead of its oldest trail date, and nothing showed it. The dates are now read. Where a page
has trail lines in a date format the script does not know, the plan opens with an `undated:` line naming it.

**Score:** 2

#### Pull Request

Read trail dates in a callout or in bold when raising a page
