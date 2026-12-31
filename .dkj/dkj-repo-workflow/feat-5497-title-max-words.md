## feat/5497-title-max-words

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

Issue #5497: an optional word limit for new task and calendar titles in a life hub. Verified first: no skill or
manual page names a limit, and the related title rules (#5225, #5318, #5405, #5493) are all in place.

### CREATE

- [x] Ian's manual: the rule, beside the other title rules, as an optional `title word limit`
- [x] `inbox-sync`, `inbox-sweep` and `agenda-sync`'s `own-title.md`: the setting; `agenda`: the same limit for its card
- [x] Two exceptions the issue did not name: a row that carries the literal Google title has no limit, because the
  sync compares it with Google, and `task-phases`' recurring copy keeps its original's title

### TEST

- [x] Text only; the lint and test gates run in `ship-pr`

### DEPLOY: feat/5497-title-max-words

A life hub can set a maximum number of words for new task and calendar titles.

**Score:** 2

#### What makes this deploy extra special

A life hub can name a `title word limit` (for example `8`) in the settings of `inbox-sync`, `inbox-sweep` and
`agenda-sync`. A new card's title, and a calendar row's own title, then stay within that many words, and the
reason and details go in the first line of the text. A year or period behind a closing comma does not count,
and existing titles are never renamed for their length. A hub that names nothing sees no change, and one that
bridged this in its schema can drop the bridge once it names the limit.

**Score:** 2

#### Pull Request

A new task or calendar title stays within a maximum number of words
