## docs/5197-logbook-type-ladder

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

### CREATE

- [x] Ian's manual: new rule *Every Update carries a `Type`, chosen top to bottom on a decision ladder* (#5197), the six rungs in the shared core's own words with the consumer's values as the example; the trail-line rule reads the kind from `Type` first
- [x] The Logbook Stop hook prompt (`hooks/hooks.json`) fills Type by the ladder
- [x] `tasks-to-dossier` (action), `log-mental-block` (observation), `inbox-sweep` (the ladder; a payslip or confirmation is a document) and `obsidian-issues-sweep` (closing is an action) name the Type they write

### TEST

- [x] `hooks.json` still parses as JSON; the edits are prose only. The gates run in `ship-pr`.

### DEPLOY: docs/5197-logbook-type-ladder

Every Logbook note now carries a `Type`, chosen top to bottom on a decision ladder where the first yes wins: decision, conversation, document, action, state, observation, each the hub schema's own value. A finished task is an action, a moment an observation, a payslip or purchase a document. Ian's manual states the rule, and the Logbook Stop hook, `tasks-to-dossier`, `log-mental-block`, `inbox-sweep` and `obsidian-issues-sweep` fill it ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), [#5197](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5197)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's log table no longer shows the same kind of log under different types, or a kind without one.

**Score:** 2

#### Pull Request

lifehub: Type required on every Logbook note, chosen with a decision ladder

