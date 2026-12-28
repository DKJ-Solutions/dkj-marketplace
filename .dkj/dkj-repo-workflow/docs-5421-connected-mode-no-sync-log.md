## docs/5421-connected-mode-no-sync-log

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

Issue #5421: `SYNC-LOG-portable.md` said a Git-connected store's back-flow PR owes a sync-log entry, while
`sync-main`'s page says none is written in that mode, and the connected store froze its log at its cutover. The page
follows the skill and the practice; no script enforces an entry, so the repair is the page alone.

### CREATE

- [x] The connected-mode section: no sync-log entry is owed, the bot commits and the back-flow PR are the record, and the log is frozen as history at the cutover, with a dated line at its top.
- [x] A rejected write-back's manual reconciliation is recorded in its own commit and PR, no longer "the way you would record a sync".

### TEST

- [x] A search of the plugins finds no other statement that the connected mode owes a sync-log entry; the one link into the section (`WORKFLOW-portable.md`) still resolves, its heading unchanged.
- [x] No script reads a sync-log entry in this mode: `Get-ShopifySyncLogPath` is read only by `sync-main.ps1` and `adopt-shopify-floor.ps1`.

### DEPLOY: docs/5421-connected-mode-no-sync-log

The sync-log page no longer asks a Git-connected store for a sync-log entry that nothing writes. In that mode the
Shopify bot's commits on the deploy branch and the back-flow PR are the record, and the store keeps its
`SYNC-LOG.md` as history from the cutover, with a line at its top saying from which date.

**Score:** 2

#### What makes this deploy extra special

A store moving to the connected mode is no longer told to keep a log that stops being filled.

**Score:** 2

#### Pull Request

SYNC-LOG-portable: a Git-connected store owes no sync-log entry; the bot commits and the back-flow PR are the record

