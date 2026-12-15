## fix/5186-hub-decisions-not-now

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

Port the #5185 repair to the hub variant (#5186): a Not-now writes a dated line below the question, the
next pass skips it until something moves, and a second Not-now re-parks the issue under what it waits on.

### CREATE

- [x] `obsidian-issues-sweep-decisions`: step 1 skips a deferred or re-parked question, step 2 offers Re-park in place of a second Not now, step 3 writes the Not-now and Re-parked lines, step 4 reports both
- [x] `obsidian-issues-sweep` step 4: a Not-now or Re-parked line is no decision line

### TEST

- [x] Docs only, no script changed: read back against #5185's wording in `github-issues-sweep-decisions`; the hub has no comment author, so the forged-record guard is the report line (as step 4 of the hub sweep already does for decisions); the gates run in ship-pr

### DEPLOY: fix/5186-hub-decisions-not-now

`obsidian-issues-sweep-decisions` now writes a dated **Not now** line below a hub issue's question, skips
that issue on the next pass until something moves, and on a second Not-now asks what the issue really
waits on and re-parks it under that label or waits-on link, the hub's half of #5185
([`obsidian-issues-sweep-decisions`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep-decisions/SKILL.md), [#5186](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5186)).

**Score:** 3

#### What makes this deploy extra special

An owner who answers the hub's open questions is no longer asked again about one they already deferred,
and a question deferred twice moves to what it actually waits on.

**Score:** 3

#### Pull Request

obsidian-issues-sweep-decisions records a Not-now and re-parks a repeated one

