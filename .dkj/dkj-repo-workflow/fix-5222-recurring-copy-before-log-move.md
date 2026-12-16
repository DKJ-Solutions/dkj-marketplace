## fix/5222-recurring-copy-before-log-move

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

Inbound #5222, verified against the tree after #5218 landed. Under the flat shape `tasks-to-dossier`
moves a finished card to the log folder and rewrites its date to the completion date and its kind to an
action, while `task-phases` step 1 reads only the Tasks folder. Moved first, a recurring card either gets
no copy at all (as the skill reads) or, as the consumer measured, a copy improvised from the log note with
the completion date + 1 year and the wrong kind. The tree shape is unaffected: there the card stays where
`task-phases` reads it. Since #5218 this covers every mapped interval, not only yearly.

### CREATE

- [x] `tasks-to-dossier`: under the flat shape a finished recurring card waits, untouched and reported, until its open copy exists in the Tasks folder; its settings take what makes a card recurring from Instellingen task-phases where they leave it out.
- [x] `task-phases` step 3: the original of a copy is always a finished card read in step 1, never a note in the log folder.

### TEST

- [x] Read back both skills: the wait names the same recurrence test as `task-phases` step 3, writes nothing new (the hard limits stand unchanged), and the report lists the waiting cards.
- [x] Copy edit and security review on the diff.

### DEPLOY: fix/5222-recurring-copy-before-log-move

In a life hub of the flat shape, a recurring task card no longer loses its next occurrence when
[`tasks-to-dossier`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/tasks-to-dossier/SKILL.md)
runs before [`task-phases`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/task-phases/SKILL.md).
A finished recurring card now stays in the Tasks folder, untouched and named in the report, until its open
copy exists, and `task-phases` copies only from a finished card in the Tasks store, never from a log note
whose `Date` and `Type` were already rewritten. The two scheduled tasks start together after a wake-up, so
their order was never fixed ([#5222](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5222)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's yearly and monthly tasks come back on the right date, whichever of the two morning runs starts first.

**Score:** 3

#### Pull Request

lifehub: a recurring card moves to the log only once its next copy exists

