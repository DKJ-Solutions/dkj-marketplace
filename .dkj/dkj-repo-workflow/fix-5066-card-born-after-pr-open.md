## fix/5066-card-born-after-pr-open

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

#5066: #5060's born-after-close check (#5058) compares the Asana card's `created_at` with the issue's
`closed_at` only. #5058's own card was created four minutes BEFORE the merge closed the issue, but
twenty minutes AFTER the closing PR #5060 opened, so it was still told "the result follows" and the
issue was labelled `result-owed`. The boundary #5058 meant is "born after the work was done", and the
opening of the merged pull request that closes the issue marks it.

The repair reads that opening from the issue timeline's `cross-referenced` events (a merged same-repo
pull request whose body carries a closing keyword against the issue). That endpoint sits under the
`issues` scope the workflow already holds, so no permission widens. The `bwj`-label time the issue
also proposed was declined, because a session that labels at filing creates its card right after, and
that card would read as late. A failed read judges on `closed_at` alone, as before.

### CREATE

- [ ] TODO: the first step of this branch

### TEST

### DEPLOY: fix/5066-card-born-after-pr-open

**Score:**

#### What makes this deploy extra special

**Score:**

#### Pull Request

asana-closed-message: a card created after the closing PR opened owes no result

