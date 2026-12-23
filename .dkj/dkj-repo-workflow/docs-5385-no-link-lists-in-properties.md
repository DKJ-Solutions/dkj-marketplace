## docs/5385-no-link-lists-in-properties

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

#5385, with the owner's three later amendments: the rule covers every note of a vault, not only reports,
`Links (strong)` and `Links (weak)` included, and a report's organisation links to its library page.

Two readings the issue leaves open, chosen here: a relation with a meaning of its own (`About`, a story's
`People`, a group page's `Children`) is not a list of links and stays; and a hub whose schema still
declares link properties follows its schema until it drops them, so an update breaks no hub.

### CREATE

- [x] Ian's manual: the rule itself (*A note carries no list of links in its properties*), and the four
  passages that still sent links to the properties
- [x] Onyx's manual and agent def: a strong or weak link is a wikilink under *See also*
- [x] Auden's and Rebecca's manuals: sources in the bibliography, handed over as citations
- [x] `vault-schema.md` and the `vault-check` page: writers add no undeclared list; a hub without link
  properties names its node folders in `-SeeAlsoFolder`

### TEST

- [x] Searched both plugins for link properties, reference relations and strong or weak links
- [x] Read `check-links.ps1`: `-SeeAlsoFolder` takes any vault folder, so the orphan check needs no change
- [x] Edith's copy edit: findings worked in

### DEPLOY: docs/5385-no-link-lists-in-properties

In a markdown vault a note no longer carries a list of links in its properties (#5385). A source goes in
the text: under *Bibliography* in a report, under *Sources* in any other note. A related note goes under
*See also*, strong and weak links included. A relation with a meaning of its own, such as a log's
`About`, stays a property. A hub whose schema still declares link properties follows its schema until it
drops them.

**Score:** 2

#### What makes this deploy extra special

The property panel of a hub's notes stays short, and a reader of a report or its PDF sees the sources.
A hub that drops its link properties names its node folders in `vault-check`'s `-SeeAlsoFolder`, so its
orphan check keeps working.

**Score:** 2

#### Pull Request

No list of links in a note's properties: sources and related notes go in the text
