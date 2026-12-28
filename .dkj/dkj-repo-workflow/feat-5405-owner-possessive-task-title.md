## feat/5405-owner-possessive-task-title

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

- [x] Ian's manual, *A task card's title and first body line are the instruction*: a date in a title
  comes last after a comma (with the verb chosen so it does not read as the time to act), and under the
  new Tasks setting `owner possessive: yes` the owner's own thing takes the possessive after the verb,
  within the issue's limits (never someone else's thing, never before a technical name, twice where two
  things are the owner's, a closed card keeps its title). The example title becomes
  `Verstuur de BTW-aangifte, Q4 2026`.
- [x] `inbox-sync` and `inbox-sweep` list the optional `owner possessive: yes` setting; `inbox-sync`'s
  title step and example follow the rule; `task-phases` keeps the comma when it moves the period.

### TEST

- [x] Docs only, so `ship-pr`'s gate checks links, provenance and integrity. Grepped the plugins for the
  old example `Dien de BTW-aangifte`: no copy left.

### DEPLOY: feat/5405-owner-possessive-task-title

Life hub task titles put a date last, after a comma (`Verstuur de BTW-aangifte, Q4 2026`), so a period
no longer reads as the time to act. A hub can also set `owner possessive: yes` in its Tasks settings to
have every card name the owner's own thing with *mijn* after the verb.

**Score:** 2

#### What makes this deploy extra special

Cards that `inbox-sync`, `inbox-sweep` and Ian write now end on their period (`Haal de medicatie op bij
de apotheek, DEC 2026`), and a recurring copy keeps that comma. Add `owner possessive: yes` to your Tasks
settings if your hub names what is yours with *mijn*; without it, nothing else changes.

**Score:** 2

#### Pull Request

lifehub: a task title names the owner's own with 'mijn' after the verb, and its date last

