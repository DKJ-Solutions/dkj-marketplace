## docs/5364-tension-property-name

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

Inbound #5364: the tension property's name becomes a hub setting, `tension property` (default `Tension`),
declared once in `settings-lookup.md` like `hub shape`, instead of renaming every mention. Each page's
defining mention points at it; `audit-mine.ps1` already takes `-TensionProperty` and reads only the number.

### CREATE

- [x] `settings-lookup.md`: section *The tension property's name*: default, own-name values and board, schema wins, every `Tension` means the hub's name
- [x] Ian's and Quinn's manuals: the defining bullet names the setting
- [x] Quinn's subagent and `tasks-to-dossier`: the hub's name beside `Tension`

### TEST

- [x] the anchor `#the-tension-propertys-name` matches the new heading; relative links checked from each file's folder

### DEPLOY: docs/5364-tension-property-name

The intensity scale on a life hub's subject pages no longer has to be called `Tension` (#5364). A hub names
it through the `tension property` setting or a folder's `_rules.md` (`Tensity`, valued `tensity-1` to
`tensity-8`), declared once in
[`settings-lookup.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md#the-tension-propertys-name),
and Ian, Quinn and `tasks-to-dossier` then write and read that name. `obsidian-mine-audit` already took it as `-TensionProperty`.

**Score:** 3

#### What makes this deploy extra special

A hub that renamed the property stops getting a stray `Tension:` key on new pages, and its plans board no
longer misses pages written under the old name.

**Score:** 3

#### Pull Request

The tension property's name is a hub setting

