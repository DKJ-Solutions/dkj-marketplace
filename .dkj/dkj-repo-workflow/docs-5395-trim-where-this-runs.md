## docs/5395-trim-where-this-runs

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

Issue #5395: cut the always-on paragraph down to a pointer, and keep its facts in the system administrator's lens.

### CREATE

- [x] Cut the paragraph in `dkj-specialists.md` to three lines with two pointers.
- [x] Add the one fact the lens lacked (the session-check dispatcher, #3472), and correct the plugin it names for `roster-sessioncheck`.

### TEST

- [x] Read the lens passage: the two Stop hooks and the `claude-home-sessioncheck` snapshot were already there.
- [x] `hooks.json` confirms that `roster-sessioncheck` ships with `dkj-specialists-developers`.

### DEPLOY: docs/5395-trim-where-this-runs

The always-on roster page no longer spends a full paragraph on which hooks run where. It keeps one short
pointer to the adoption page and to the system administrator's lens, which already carried the facts. That
lens also named the wrong plugin for `roster-sessioncheck`: it ships with the developers team, not the core
team.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Trim 'Where this actually runs' from the always-on roster page

