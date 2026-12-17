## docs/5249-library-page-wikipedia-form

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

Inbound #5249: a consumer hub's reference library had no test for what a page there must look like.
Verified on pickup: Ian's manual carries the encyclopedia test for subject pages (#5020, #5031, #5235)
but none for the library, and no lifehub skill writes a library page, so the manual is the one place.

### CREATE

- [x] Ian's manual (specialist-04-03): a new bullet after *A note that cannot be an encyclopedia
  article*, carrying the five-point form test for a library page, without notability.

### TEST

- [x] Doc-only change; `ship-pr`'s gates (plugin integrity, links) judge it.

### DEPLOY: docs/5249-library-page-wikipedia-form

Ian's manual now carries a five-point form test for a page in a life hub's reference library: one
thing under its own name, a lead that says what it is, neutral and without the owner, no how-to, and
content of its own. Wikipedia's notability bar is left out, so a person, a product or a book still
belongs there. A page that fails changes or moves, like a subject page that fails the encyclopedia
test (#5249).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees Ian stop filing research reports, how-tos and empty stubs into the library once they
take the release; until then their own rules page carries the test.

**Score:** 3

#### Pull Request

Ian: a library page has the form of a Wikipedia page, without notability
