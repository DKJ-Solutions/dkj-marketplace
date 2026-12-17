## docs/5235-article-or-section-test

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

Small-change lane: one manual passage. Placed after the main-page/sub-pages sentence, a few lines below
the lemma passage #5233 edits (PR #5237), so the two branches do not touch the same lines.

### CREATE

- [x] Ian's manual: the article-or-section test for a part of a subject, the *X of Y* signal, merging a section page into its `Parent` with the old name as an alias, and a list of sources going to the references store

### TEST

- [x] Doc-only change; the gates run in ship-pr.

### DEPLOY: docs/5235-article-or-section-test

Ian's manual now tests a subject page in a life hub against Wikipedia (#5235): would this subject get
its own article, or a section in the article about its `Parent`? An incident, a part or a step of a
subject is a section, a name shaped *X of Y* is the signal, a page that is really a section is merged
into its `Parent` with its old name kept as an alias, and a list of sources becomes separate notes in
the hub's references store.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose subjects have split into episode pages ("Purchase of the server") gets one page
per subject again, the next time the librarian places or tidies one.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a Wiki page in Subjects passes the article-or-section test

