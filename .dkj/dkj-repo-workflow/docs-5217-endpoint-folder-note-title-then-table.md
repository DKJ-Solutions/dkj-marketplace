## docs/5217-endpoint-folder-note-title-then-table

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

Resolves #5217 and #5215 together: both rewrite the same sentence of Ian's manual ("shows, under the
decision question, the view"), so two branches would conflict on it, and #5217's rule (nothing between
the h1 and the table) already rules out #5215's heading.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`, the flat-shape paragraph): an endpoint folder note shows
      its view right under its h1, nothing between (#5217); no decision-question heading on an endpoint,
      only on a folder note with answers (#5215); explanation goes in `_rules.md` or on the parent folder note.
- [x] `vault-check` SKILL.md: the endpoint definition no longer speaks of a decision question that is *None*.

### TEST

- [x] Docs only; no script reads the heading (`check-links.ps1` finds endpoints by structure, #4955), so
      no check changes. Grep over the lifehub plugin finds no other writer of a decision-question heading.

### DEPLOY: docs/5217-endpoint-folder-note-title-then-table

In a flat life hub, Ian now writes an endpoint folder's note as its title followed directly by its table:
no `## Decision question` heading saying only "None.", and no introduction above the table. What explains
the folder goes in its `_rules.md` or on the folder note above it. A decision-question heading stays on
folder notes that have subfolders to choose between
([#5217](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5217),
[#5215](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5215)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who opens an endpoint folder sees its table at once, instead of scrolling past a heading that said nothing.

**Score:** 2

#### Pull Request

Ian's manual: an endpoint folder note shows its table right under its title
