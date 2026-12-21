## feat/5368-split-colour-property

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

Inbound #5368, with the owner's refining comment: a hub may split `Colour` into an open property
(the open colour at every tensity) and a settling property that is always its mirror.

### CREATE

- [x] `settings-lookup.md`: a section "The colour properties' names" -- one field or the open/settling pair, the mirror rule
- [x] `audit-mine.ps1`: `-OpenColourProperty` / `-SettlingColourProperty`; split mode checks the open colour at every tension and the mirror by list position
- [x] `obsidian-mine-audit` SKILL.md, Ian's and Quinn's manuals, Quinn's subagent, `agenda-sync`, `inbox-sync`, `tasks-to-dossier` name the hub's colour property and the mirror rule

### TEST

- [x] `obsidian-mine-audit.tests.ps1`: 85 passed, 0 failed, the 8 new split-mode asserts included
- [x] `check-plugin-integrity.ps1`: 0 errors

### DEPLOY: feat/5368-split-colour-property

A life hub may split the colour of its subject pages into two properties (#5368), for example `Colour (tense)`
and `Colour (calm)`, named in
[`settings-lookup.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md#the-colour-properties-names).
The open property keeps the colour the story began with at every tensity. The calm one is always its mirror and
is never picked separately. `obsidian-mine-audit` checks both through `-OpenColourProperty` and
`-SettlingColourProperty`, while a hub with one `Colour` field works as before.

**Score:** 3

#### What makes this deploy extra special

On a hub that split the field, the audit no longer reports a false colour finding on every page, and new pages
no longer get a stray `Colour` key.

**Score:** 3

#### Pull Request

A hub may split Colour into Colour (tense) and Colour (calm)

