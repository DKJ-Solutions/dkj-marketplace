## docs/5274-no-decision-question-for-fact-folders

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

Inbound #5274 (owner decision 2026-12-18): a flat hub's folder note asks a decision question only where
the boundaries can be vague. A folder whose subfolder a fixed fact settles (a year, a tempo) carries none.

### CREATE

- [x] Ian's manual: the shape sentence names the exception; after the endpoint passage, the rule (a
      decision question compares vague boundaries) and the fact-settled exemption (no question, no
      shared-test embed, one `##` heading per subfolder with its description).
- [x] `inbox-sync` SKILL.md: a folder note without a decision question is placed by the fact, not
      reported as a crack.
- [x] Checked `vault-check`: no check requires a decision question on a folder with subfolders, so no
      script change.

### TEST

- [x] Docs only; read the diff against the issue's three asks (rule, exemption, affected passages).

### DEPLOY: docs/5274-no-decision-question-for-fact-folders

In a hub with the flat, question-driven shape, a folder whose subfolder a fixed fact settles (the year
of an event, the tempo in a playlist's name) no longer gets a decision question or the shared-test
embed. Its folder note lists one `##` heading per subfolder, each with a one-line description, and
`inbox-sync` places a card there by that fact instead of reporting a crack.

**Score:** 2

#### What makes this deploy extra special

Year folders stop asking "which year?", and there is no new answer to add each January.

**Score:** 2

#### Pull Request

Ian's manual: a decision question only where the boundary can be vague

