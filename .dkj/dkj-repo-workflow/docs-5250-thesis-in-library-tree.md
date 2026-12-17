## docs/5250-thesis-in-library-tree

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

Inbound #5250: the consumer hub moved its theses folder out of the owner's Subjects into the library
tree. Verified on pickup: Ian's manual (#5234) and Auden's manual still place a thesis in a subjects
folder of its own.

### CREATE

- [x] Ian's manual (specialist-04-03): a Thesis page lives in the library's `Theses/`; the library
  decision question gains the report branch, asked first; its `Parent` is the owner's chapter.
- [x] Auden's manual (specialist-06-30): a long-form report for a flat hub is delivered for the
  library's `Theses/`.

### TEST

- [x] Doc-only change; `ship-pr`'s gates (plugin integrity, links) judge it.

### DEPLOY: docs/5250-thesis-in-library-tree

In a flat life hub, a Thesis page now lives in the library tree's `Theses/` folder instead of a
subjects folder of its own: a research report answers a question that stands without the owner, so it
is knowledge. The library decision question asks for the form first, and the report's `Parent` points
at the owner's chapter page it concerns. Ian's and Auden's manuals both carry it (#5250, moving #5234).

**Score:** 2

#### What makes this deploy extra special

A hub owner who keeps theses under Subjects sees Ian and Auden place new reports in the library
instead, so their own folder has to move once (the consumer that asked already moved it).

**Score:** 3

#### Pull Request

Ian and Auden: a Thesis page lives in the library tree, not under Subjects
