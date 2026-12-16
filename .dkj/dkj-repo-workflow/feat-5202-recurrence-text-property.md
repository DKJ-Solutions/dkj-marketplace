## feat/5202-recurrence-text-property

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

Resolves #5202. The issue says `task-phases` already reads a text repetition property; the plugin's
`task-phases` actually names a yearly **checkbox**, so a shared text property would break its yearly
copy. It takes the same optional setting here.

### CREATE

- [x] `agenda-sync`: optional **recurrence property** setting (text, yearly value plus optional
  monthly/quarterly/weekly values) that replaces the Jaarlijks checkbox; the RRULE-to-value mapping in
  step 2; checkbox stays the default.
- [x] `agenda`: reads the same setting from `agenda-sync`'s settings, for yearly detection and new rows.
- [x] `task-phases`: the same optional setting for its yearly check and yearly copy.

### TEST

- [x] Procedure text only, no script touched; the gates run in `ship-pr`.
- [x] Read back: every "Jaarlijks on/ticked" and "yearly box on" in the three skills resolves through
  the one alias each step 0 / column list declares.

### DEPLOY: feat/5202-recurrence-text-property

A life hub can now give its calendar rows and its task cards one shared "does this come back?" property.
Where the settings of [`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md)
name a **recurrence property** (a text property and its value for yearly, plus optional values for
monthly, quarterly and weekly), `agenda-sync` writes that value from the event's RRULE instead of
ticking the `Jaarlijks` checkbox, and `agenda` reads it to tell a yearly row. `task-phases` takes the
same optional setting for its yearly copy. A hub that names nothing keeps the checkbox, unchanged.

**Score:** 2

#### What makes this deploy extra special

Before this, a vault hub could not use one recurrence property for calendar rows and task cards: Obsidian
gives a property name one type, and the skills needed a checkbox. Hubs that adopt it switch over in their
settings, with no fixed date.

**Score:** 2

#### Pull Request

lifehub: agenda, agenda-sync and task-phases may read the yearly flag from a text recurrence property

