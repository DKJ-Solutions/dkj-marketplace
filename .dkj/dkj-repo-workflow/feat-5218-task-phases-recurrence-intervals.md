## feat/5218-task-phases-recurrence-intervals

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

#5218: a hub with a recurrence property holding monthly/quarterly/weekly values gets no next card for
those, so the series stops once the card is ticked off. Settings map each value to an interval; step 3
copies by it; an unmapped value stays left alone, as today.

### CREATE

- [x] `task-phases` SKILL.md: step 0 names the optional **intervals** (value -> +N days/months/years,
      yearly always +1 year); step 3 copies any done card that is yearly or carries a mapped value, with
      the same duplicate check (same title + same recurrence, or same title + new deadline), the
      date arithmetic spelled out (month end clamps; counted from the original's deadline; one copy,
      never a catch-up run); description, step 2, hard limits and report say "recurring".
- [x] The four places that said task-phases copies only yearly cards follow: `someday-round`, Astrid's
      manual, Ian's manual (the deadline rule's aside), `agenda-sync`'s no-duplicate note.

### TEST

- [x] Docs-only skill (no script behind `task-phases`); grep over the lifehub plugin finds no other
      reader of "yearly copy". A hub that maps no intervals reads step 3 exactly as before.

### DEPLOY: feat/5218-task-phases-recurrence-intervals

A life hub's [`task-phases`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/task-phases/SKILL.md)
now continues weekly, monthly and quarterly series too, not only yearly ones. Where the settings map a
recurrence value to an interval (`Maandelijks` = +1 month, say), a finished card holding it gets one open
copy at its next occurrence, with the same duplicate check and reset as the yearly copy. A value the
settings map no interval for is left alone, as before, so a hub that adds nothing sees no change
([#5218](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5218)).

**Score:** 3

#### What makes this deploy extra special

A monthly or quarterly task in a vault hub no longer silently stops repeating once it is ticked off: one settings line per interval keeps the series going.

**Score:** 3

#### Pull Request

task-phases: copy a finished card by its recurrence interval, not only yearly

