## feat/5310-task-card-no-colour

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

Inbound #5310: the owner of a life hub decided on 2026-12-19 that a task card carries no `Tension`, `Colour` or
`Fulfilled`, because its deadline sets the tension and its phase shows it. This reverses #5206 for tasks.
Calendar items keep `Colour`, and subject pages keep `Tension` and `Colour` (#5257).

### CREATE

- [x] Ian's manual (04-03): the rule becomes *Every calendar item carries its story's colour*, and a task card carries none of the three; the "card on a quest's route copies the page's colour" clause is gone
- [x] Quinn's manual (04-35): a goal on the route carries no colour, replacing the copied colour
- [x] `inbox-sync`: no colour setting, and no colour on a new card
- [x] `agenda-sync`: the colour property is the core field of every calendar item, and its pointers use the new rule title
- [~] `task-phases`: nothing to change; its only colour is a book's (Tension), not a card's, and a dropped schema field is already never written

### TEST

- [x] no pointer left to the old rule title, and no writer told to give a task card a colour (grep over `plugins/dkj-specialists`)
- [x] review: Edith and Sebastian clean; no stale pointer or contradiction, and Edith's optional notes need no change

### DEPLOY: feat/5310-task-card-no-colour

A life-hub task card no longer carries a colour: no writer gives a card `Tension`, `Colour` or `Fulfilled`,
because its deadline already sets the tension. `inbox-sync` drops its colour setting, and a goal placed on
a quest's route no longer copies the page's colour. Calendar items keep `Colour` (`agenda-sync` is
unchanged in behaviour), and subject pages keep `Tension` and `Colour`.

**Score:** 2

#### What makes this deploy extra special

A hub's new task cards stop showing up as incomplete for a colour nobody needs to pick.

**Score:** 2

#### Pull Request

lifehub: a task card carries no colour, its deadline sets the tension

