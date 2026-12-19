## feat/5309-finished-card-stays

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

Inbound #5309: under `hub shape: flat`, `tasks-to-dossier` moves a finished card to the log folder,
where it becomes a log note. A consumer hub wants a card to work like a hub issue instead: open or closed,
and staying where it is. Add the optional setting `finished card: stays`, with the default unchanged.
Binding owner comment: only the owner ticks a task's done box, and no skill sets it.

### CREATE

- [x] Ian's manual (04-03): new rule *Under the flat shape a hub may let a finished card stay*; the task-added rule notes that the card does not move under the setting
- [x] `tasks-to-dossier`: the setting; no move; only the completion date and processed box are written on the card; a separate *Task closed: <title>* log with the card and its dossier in `About`; no skill sets a done box (hard limits, report)
- [x] `task-phases`: a closed card (completion date filled) keeps its phase; a card whose processed box is on gets no second copy
- [x] `someday-round`: closes a card in place (done box off, completion date filled, one closing body line), with the hard limit carved out for that line
- [x] `inbox-sync` and `inbox-sweep`: the Mail ID lookup reads closed cards in the Tasks folder too
- [~] the new-card log naming the card in `About` (item 2): already the rule since #4986 (manual, *Creating a task card writes a Logbook entry*), so nothing to change

### TEST

- [x] the default reads as before: every new passage is gated on `finished card: stays`, and no changed line touches the trail-heading phrases #5311 rewrites
- [x] review: Sebastian clean, his advisories applied (the card's trail line named among its writes in both places; the closing-log title is data); Edith clean, her wording fixes applied (one title wording, "by default" in the manual's rationale, the rule title in the `inbox-sweep` pointer, "closed without being done" throughout); her item 7 is already covered by #4986, and the long `tasks-to-dossier` paragraph keeps its shape

### DEPLOY: feat/5309-finished-card-stays

A flat-shape life hub can now keep a finished task card where it is: with the new optional setting
`finished card: stays`, a card is open or closed like a hub issue instead of being moved to the log folder.
`tasks-to-dossier` writes the card's completion date and processed box, and a separate *Task closed* log
linking the card and its dossier. `someday-round` closes a card in place. `task-phases` leaves a closed
card's phase alone and makes no second copy. `inbox-sync` and `inbox-sweep` find a mail's card among
closed cards too. No skill ever sets the done box: only the owner ticks a task off. A hub without the
setting keeps today's move.

**Score:** 3

#### What makes this deploy extra special

A hub that tracks its tasks like issues keeps a closed card where it is, with its own fields and its
log trail intact, so the card's history stays in one place instead of being converted into a log note.

**Score:** 3

#### Pull Request

lifehub: under the flat shape a finished task card can stay in Tasks, open or closed like an issue

