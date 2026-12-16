## docs/5213-base-table-pages-wide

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

Small-change lane: one manual bullet, no script, skill or guardrail. Inbound #5213 verified: the manual
held no width rule for pages with an embedded base, and the plugin ships no CSS, so the class is the hub's
own and the manual names it as such.

### CREATE

- [x] Ian's manual: a new bullet after the #4890/#4892 table rule -- every page that embeds a base table carries the hub's wide class in `cssclasses`, set in frontmatter and never derived by CSS from what renders.

### TEST

- [x] Read back: the bullet sits in the page-layout rules, names no repo or person, and cites #5213.

### DEPLOY: docs/5213-base-table-pages-wide

Ian's manual in [`dkj-specialists-lifehub`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says that **every page that embeds a table from a base is wide**: a folder note, a dossier or a list
page carrying `![[<name>.base#<view>]]` or a `base` code block gets the hub's wide class in its
`cssclasses` frontmatter. The width is set in frontmatter, never derived by CSS from what renders, since a
`:has(.bases-embed)` rule made a page change width while scrolling
([#5213](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5213)).

**Score:** 2

#### What makes this deploy extra special

A hub owner gets every new page with a table laid out full width, without having to widen it by hand.

**Score:** 2

#### Pull Request

Ian's manual: every page that embeds a base table is wide

Plugins: dkj-specialists-lifehub
