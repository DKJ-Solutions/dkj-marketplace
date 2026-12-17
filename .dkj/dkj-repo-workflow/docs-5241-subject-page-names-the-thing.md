## docs/5241-subject-page-names-the-thing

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

Issue #5241 (and its comment, the owner's extension the same day): extend the lemma rule in Ian's
manual so a page in the owner's part of the hub names the owner's thing (brand + thing), not the
bare brand, and a subject that exists apart from the owner gets a handbook page plus an
*owner's subject* page, linked both ways.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): the brand + thing rule, the rejected parentheses,
  the alias, and the two-page split for a subject that exists apart from the owner, beside the
  lemma rules of #5057 and #5233.

### TEST

- [x] Doc-only change; the rule sits in the same paragraph as the lemma and no-date rules it extends,
  and cites #5241. The gates run in ship-pr.

### DEPLOY: docs/5241-subject-page-names-the-thing

Ian's manual now says a page in the owner's own part of a life hub names what the owner has, not the
bare brand (#5241): "Netflix subscription" or "GitHub account", never "Netflix", with the old bare
name kept as an alias and no disambiguation in parentheses. A subject that also exists apart from the
owner gets two linked pages: the subject itself under its bare name in the library's handbook, and
*owner's subject* in Subjects.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose personal pages carry bare brand names now has the librarian name them by what
the owner holds there, so links and search say at a glance whether a page is about the company or the
owner's account. Noticed when such a page is next placed or renamed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a page in Subjects about the owner's account names the thing, not the bare brand

