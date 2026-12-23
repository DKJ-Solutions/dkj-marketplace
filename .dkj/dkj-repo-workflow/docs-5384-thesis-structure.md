## docs/5384-thesis-structure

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

#5384, with the owner's four later amendments in its comments. The last amendment wins: the table of
contents comes before the summary, and there is no foreword and no introductory paragraph.

### CREATE

- [x] Auden's manual: *The thesis structure* rewritten as one fixed order, with what is left out and why
- [x] Ian's manual: the same order where it places a thesis, the table of contents under a thesis's title,
  and the link to the owner's chapter under the hub's own field name instead of a hard-coded `Parent`
- [x] Ian's manual: dropped the clause that gave `Parent` meaning on "a main page and its sub-pages" in a
  flat hub, which contradicted #5322 in the same file (a group's member carries no `Parent`)

### TEST

- [x] Searched both plugins for the old section names and for `Parent` on a thesis: no old order is left
- [x] The order in both manuals checked against the issue and each of its comments

### DEPLOY: docs/5384-thesis-structure

A thesis-style report now follows the order of a real-world thesis: title, table of contents, *Summary*,
numbered chapters, *Bibliography*, *Appendices*, then *See also* and the edit history. The *About this
report* section, the *Foreword* and the introductory paragraph are gone; the title-page data are the
note's properties. The link from a report to the owner's chapter follows the field name in the hub's
schema instead of a hard-coded `Parent` (#5384).

**Score:** 2

#### What makes this deploy extra special

A new report by the long-form writer reads like a real thesis, and a life hub that kept this form in its
own rules as a bridge can drop it. Existing reports are not rewritten.

**Score:** 2

#### Pull Request

The thesis structure follows real-world theses
