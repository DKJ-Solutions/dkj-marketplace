## fix/5226-task-card-type-only-where-schema-has-it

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

Inbound #5226 and its same-day widening: `log-mental-block` hard-coded the task type `Reminder`, which
a consumer hub renamed and then dropped from its Tasks schema altogether. No skill script writes a task
type (the four skills have no `.ps1` that does), so the change is prose: no type is hard-coded, and a
type is written only where the settings name one and the Tasks schema has the field. Events, quests and
Logbook entries keep their `Type`.

### CREATE

- [x] Ian's manual: new rule *A task card carries a Type only where the hub's Tasks schema has one*.
- [x] `log-mental-block`: the reminder card no longer writes `type Reminder`.
- [x] `inbox-sync` and `inbox-sweep`: the type from the settings only where the Tasks schema has it.
- [x] `task-phases`: the yearly copy does not copy a property the Tasks schema no longer has.

### TEST

Doc-only; the gates prove links and structure. Searched the lifehub plugin for `Reminder` and for a
task or card `type`: the remaining hits are Events types and the prose word "reminder".

### DEPLOY: fix/5226-task-card-type-only-where-schema-has-it

A life hub's task card carries a `Type` only where the hub's Tasks schema has that field (#5226).
`log-mental-block` no longer hard-codes the type `Reminder` on its follow-up card, `inbox-sync` and
`inbox-sweep` write the type from their settings only where the schema has it, and `task-phases`'
yearly copy drops a property the schema no longer names, so a hub that renames or removes its task
types gets no cards that `vault-check` reports as outside the pick list.

**Score:** 3

#### What makes this deploy extra special

A hub that dropped the task `Type` stops getting follow-up cards with a stale `Reminder` value.

**Score:** 2

#### Pull Request

lifehub: a task card carries a Type only where the Tasks schema has one

