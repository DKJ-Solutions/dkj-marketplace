## feat/5208-agenda-sync-todo-to-tasks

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

Inbound #5208: where a hub opts in, a Google reminder to act (the #5205 test answers "no") becomes a
task card in the Tasks store instead of an Agenda row. The point the issue left to settle (a finished
yearly card that lost its Google ID in the log) is settled by matching an open card by title, and by
task-phases' existing check, which already refuses a second open yearly card with the same title.

### CREATE

- [x] `agenda-sync` SKILL.md: optional **to-do in Tasks** setting (reads Instellingen task-phases for the store and card properties); the four-rule route for a to-do with no Agenda row (open card by Google ID, open card by title, done card for this instance, new card); existing rows stay where they stand; step 3 leaves a card whose event is gone alone and never pushes a card to Google; hard limits and report extended.

### TEST

- [x] Skill prose only, no script reads the setting; the gates in `ship-pr` cover links and integrity.
- [x] Walked both run orders for a yearly to-do: agenda-sync first creates the card and task-phases' step 3.1 then finds it; task-phases first copies and rule 2 links the copy. One card either way.

### DEPLOY: feat/5208-agenda-sync-todo-to-tasks

[`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md) can
now put a Google reminder to act in the hub's Tasks store instead of the Agenda. Where the settings say
**to-do in Tasks**, an event the #5205 test marks as a to-do links or updates the open task card that
already plans it (by Google ID, or by title), writes nothing when that work is already done, and
otherwise creates a new card. An existing Agenda row stays where it stands, and a hub that names
nothing keeps #5205's behaviour ([#5208](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5208)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who plans to-dos in Google Calendar no longer finds the same work twice, once in the calendar and once on the task board.

**Score:** 3

#### Pull Request

agenda-sync: put a Google reminder to act in Tasks, not in Calendar/Events

