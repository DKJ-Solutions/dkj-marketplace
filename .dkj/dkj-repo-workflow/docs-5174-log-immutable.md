## docs/5174-log-immutable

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

Inbound #5174: in a life hub a log is immutable once it lands, and a correction is a new log linking the
first in `About`. Three existing rules edited a log after it landed, and all three are reshaped: #5088's
"a later addition extends that log", #4966's "the problem note's status becomes solved" (in Ian's manual
and the Stop hook's prompt), and #5006's trail line, which a solution log linking its problem log would
have written into that log.

### CREATE

- [x] Ian's manual: a new rule, *A log is immutable once it lands*; #5088 now writes one log once the work is finished, and an addition after that is a new log; #4966 writes no status on the problem note and gives the solution note an `About` link to it; a log in a new log's `About` gets no trail line
- [x] `hooks/hooks.json`: the Stop hook prompt no longer sets the problem note's status and says never to edit it (JSON parses)
- [x] `vault-schema.md`: a note in the log folder gets a creation time only, never a last-edit property
- [x] The six skills that write logs each carry one clause pointing at the rule

### TEST

- [x] `hooks.json` parses (`ConvertFrom-Json`); the lint and test gates run in `ship-pr`
- [x] Searched the lifehub tree for any other instruction that changes a log after writing it: none (the remaining "status open" lines are about hub issue notes, not logs)

### DEPLOY: docs/5174-log-immutable

A log in a life hub is now never changed once it lands: a correction or addition is a new log that links
the first in `About`. A solved problem note keeps its original text, and the solution note links it. A
log carries no last-edit time.

**Score:** 3

#### What makes this deploy extra special

A hub owner notices it the first time a session solves a problem: the problem log stays as it was.

**Score:** 3

#### Pull Request

lifehub: a log is immutable once it lands; a correction is a new log

