## docs/5233-subject-page-no-date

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

Small-change lane: two manual passages, no script, hook, skill or manifest.

### CREATE

- [x] Ian's manual: *A lemma carries no date*, beside the lemma rule of #5057, plus the merge that a rename onto an existing lemma triggers (alias kept)
- [x] Quinn's manual: the flat-hub quest bullet names the no-date rule beside the lemma rule

### TEST

- [x] Doc-only change; the gates run in ship-pr.

### DEPLOY: docs/5233-subject-page-no-date

Ian's manual now says a subject page in a life hub carries no date in its name (#5233): no year,
month or period, so "Own server", never "Own server 2026". What happened in a given year goes in the
page's history section, and renaming a dated page onto an existing lemma merges the two, with the old
name kept as an alias. Log and plans notes may still carry a date. Quinn's manual points at the rule.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose subject pages drift into dated names now has the librarian name them by the
subject alone and fold the dated ones into it. Noticed when such a page is next placed or renamed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a page in Subjects carries no date in its name

Plugins: dkj-specialists-lifehub
