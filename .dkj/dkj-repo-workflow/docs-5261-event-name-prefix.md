## docs/5261-event-name-prefix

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

- [x] `agenda-sync` step 0: an optional name prefix per kind (birthday, every other event) in the settings
- [x] Step 2: the update rule compares Wat without the prefix as it already does without a suffix; a new row is created behind its prefix; a row lacking it is renamed on the next run through `vault-move`, which is the one-off migration; a birthday the row conventions already prefix is not prefixed twice

### TEST

- [x] Read back: the four passages cite #5261 and agree; `vault-move` exists; the settings pages beside the skill list no fields, so nothing else names the settings

### DEPLOY: docs/5261-event-name-prefix

In a life hub, `agenda-sync` can give every Agenda row a fixed name prefix per kind (for example `🎂` for
a birthday and `📅` for every other event), named in its settings. The update rule ignores that prefix
when it compares a row with the Google title, so a prefixed row is never renamed back, and a row without
it gets it on the next run.

A hub that wanted a per-folder naming form for its events had to wait on this; it can rename them now.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

agenda-sync: a fixed file-name prefix per kind of event that the update rule keeps

