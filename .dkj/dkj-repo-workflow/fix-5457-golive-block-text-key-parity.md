## fix/5457-golive-block-text-key-parity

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

`Get-GoLiveBlockText` returns an `nl` and an `en` table that must carry the same keys, and no test held them
to that (#5457). One assert closes the gap; the tables themselves are in sync, so no script changes.

### CREATE

- [x] `dkj-repo-workflow-bwj.tests.ps1`: one assert comparing the sorted key sets of the two tables

### TEST

- [x] The comparison run on its own: 40 keys in each table, equal; with one key removed from `en` it is unequal, so the assert can fail

### DEPLOY: fix/5457-golive-block-text-key-parity

The suite now fails when a text of the go-live block exists in only one of its two languages. Before, a key
added to the Dutch table and forgotten in the English one (or the other way round) would have rendered as an
empty paragraph on a colleague's Asana card, with nothing red. The two tables are in sync today, so this
prevents a failure that has not happened yet.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

golive-block-rules: a test holds the nl and en block-text tables to the same keys
