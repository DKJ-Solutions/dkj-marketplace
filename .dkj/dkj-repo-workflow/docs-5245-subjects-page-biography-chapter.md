## docs/5245-subjects-page-biography-chapter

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

Inbound #5245: a life-hub owner accepted that every page in the owner's Subjects layer is named as a chapter
of the owner's biography. Replace #5057's lemma rule in Ian's and Quinn's texts, keeping its other halves.

### CREATE

- [x] Ian's manual: a subject page is named like a chapter of the owner's biography (*<Owner>'s <topic>*, *<Owner> as <role>*, *<Owner> and <someone>*), the date, merge, bare-brand and two-pages rules restated against it, and a large chapter becomes a hub page with member pages through `Parent` and `Children` (#5245).
- [x] Quinn's manual and subagent: the quest links its chapter-named subject page.

### TEST

- [x] The gates run in `ship-pr`.

### DEPLOY: docs/5245-subjects-page-biography-chapter

In a life hub, a page in the owner's Subjects layer is now named like a chapter of the owner's biography,
with the owner in the name (*<Owner>'s money*, *<Owner> as <role>*), its old name kept as an alias. It
replaces the lemma rule of #5057, while a title-style name stays on the quest and an existing chapter still
merges. A chapter past the split threshold becomes a hub page with member pages linked through `Parent`
and `Children`.

**Score:** 3

#### What makes this deploy extra special

A page's name now says which layer of the hub it lives in.

**Score:** 2

#### Pull Request

A page in Subjects is named as a chapter of the owner's biography

