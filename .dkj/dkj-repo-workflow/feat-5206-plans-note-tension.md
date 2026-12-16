## feat/5206-plans-note-tension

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

Inbound #5206: the story's open colour (`Tension`) moves from the quest alone to every plans note (task,
calendar item, quest). Opt-in through a **colour property** setting, like #5202 and #5205. The owner
picks the colour; a task on a quest's route copies the quest's; a birthday carries none (the owner's
refinement in the issue's comment).

### CREATE

- [x] `agenda-sync` SKILL.md: optional **colour property** setting, the column list, a new row gets an empty list (a birthday none), and the colour added to what the sync never overwrites.
- [x] `inbox-sync` SKILL.md: the same setting; a new card gets an empty list, or the quest's colour where it lands on a quest's route.
- [x] Ian's manual: *Every plans note carries its story's colour*, beside the flat quest placement.
- [x] Quinn's manual: a goal placed on a quest's route copies the quest's colour.

### TEST

- [x] Skill and manual prose only, no script reads the setting; the gates in `ship-pr` cover links and integrity.

### DEPLOY: feat/5206-plans-note-tension

A life hub can now give **every** plans note its story's colour, not only a quest. Where the settings name
a **colour property** (`Tension`, say), [`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md)
and [`inbox-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sync/SKILL.md)
write it empty on a new row or card, so it shows up as incomplete until the owner picks one; a birthday
gets none. A task placed on a quest's route copies the quest's colour, in Ian's and Quinn's manuals. No
writer ever invents a colour, and a hub that names no colour property is unchanged
([#5206](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5206)).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees at a glance which of their tasks and appointments still lack the "why" colour, and a task on a quest gets its colour for free.

**Score:** 2

#### Pull Request

lifehub: every plans note carries Tension; a task on a quest's route inherits it
