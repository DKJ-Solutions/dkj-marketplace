## feat/5205-agenda-sync-event-type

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

Inbound #5205: agenda-sync sets a core `Type` on a new Events row with the test "does it happen even if
the owner does nothing?" (appointment, deadline, to-do). Opt-in through the settings, like #5202.

### CREATE

- [x] `agenda-sync` SKILL.md: optional **type property** setting (values read from the Agenda's schema where it lists them), the creation rule with its test and the under-doubt default, the column list, and the type added to what the sync never overwrites.

### TEST

- [x] Skill prose only, no script reads the setting; the gates in `ship-pr` cover links and integrity.

### DEPLOY: feat/5205-agenda-sync-event-type

[`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md) can
now give each new calendar row a type. Where a life hub's settings name a **type property**, a new row
gets one test: *does it happen even if the owner does nothing?* Yes is an appointment (or a deadline,
for a hard last date that comes anyway), no is a to-do, and under doubt an appointment. The values come
from the Agenda's schema where it lists them. An existing row keeps its type, and a hub that names
nothing gets no type, unchanged ([#5205](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5205)).

**Score:** 2

#### What makes this deploy extra special

A hub owner can now tell the to-dos they parked in Google Calendar apart from real appointments in the calendar view.

**Score:** 2

#### Pull Request

agenda-sync: set Type on a new Events row by 'does it happen if the owner does nothing?'

