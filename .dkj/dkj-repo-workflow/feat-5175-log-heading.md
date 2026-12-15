## feat/5175-log-heading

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

Inbound #5175: the consumer hub chose one name, `## Log`, for the heading above a note's trail lines
(it was `## Logbook` in a hub issue and `## Bewerkingsgeschiedenis` in a Wikipedia-layout page). The
plugin still wrote `## Logbook`. Verified on `main`: every file the issue lists carried it, plus the
shared block `specialist-shared/hub-issues-tracker.md` that feeds the subagent lines, and
`dossier-audit/audit-dossiers.ps1`, which read only `Logbook`.

### CREATE

- [x] Renamed `## Logbook` to `## Log` in Ian's manual, six skill pages, the shared `hub-issues-tracker` block and the seven lifehub subagents it is mirrored into
- [x] Ian's manual states the one name, the `[[#Log|Log]]` table-of-contents link, the two older names a reader still accepts, and what keeps its name (the `Logbook` property and folder, the `> [!logbook]` callout)
- [x] `audit-dossiers.ps1`: `-LogbookHeading` takes a list, default `Log, Logbook, Bewerkingsgeschiedenis`; the skill's usage line follows
- [x] `language-layers.md` names the Dutch legacy heading as a back-compat marker

### TEST

- [x] `dossier-audit.tests.ps1`: 29 passed. The Big house fixture now uses `## Log` (the stale-status age and the hedge exclusion both read it); the Typo fixture keeps `## Logbook`, proving the fallback

### DEPLOY: feat/5175-log-heading

Lifehub notes now get one heading above their log trail: `## Log`, in a dossier, a story and a hub issue
alike, linked from a table of contents as `[[#Log|Log]]`. Every specialist and skill that writes a trail
line writes it under `## Log`; the dossier audit reads `## Log` and still accepts the older `## Logbook`
and `## Bewerkingsgeschiedenis`, so an existing hub needs no migration to keep working.

A lifehub user notices it the first time a log is written and its trail line lands under the new heading.

**Score:** 3

#### What makes this deploy extra special

Nothing beyond the rename: an existing hub keeps working without a migration, so the user has nothing to act on.

**Score:** N/A

#### Pull Request

lifehub: the heading above a note's log trail is ## Log everywhere

