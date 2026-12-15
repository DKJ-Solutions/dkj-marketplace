## fix/5176-uncarded-bwj-close-guard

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

guard-stale-paste-block refuses a ship whose closing issue carries the mirror label, or whose diff touches the BWJ extension in the source repo, while it links no Asana task

### CREATE

- [x] `guard-stale-paste-block.ps1`: refuse a ship that closes an open issue on the board's label with no
      linked Asana task; in the source repo a diff touching the BWJ extension counts as the label
- [x] `asana-task-lib.ps1`: the one GraphQL read also returns the issue's labels
- [x] `asana-mirror-gate.ps1`: `Get-RepoMirrorSubjectPath` and `Test-DiffTouchesPath`
- [x] extension README, the hook's header and the backstop workflow's comment name the new refusal

### TEST

- [x] `guard-stale-paste-block.tests.ps1`: 197 passed, 8 of them new -- a labelled uncarded close refused, a
      diff touching the extension refused without the label, an unlabelled one, a linked one and a store's
      `bwj` passing
- [x] `dkj-repo-workflow-bwj.tests.ps1` (1319 passed) and `guard-asana-mirror.tests.ps1` (86 passed) still green

### DEPLOY: fix/5176-uncarded-bwj-close-guard

`ship-pr` and `open-pr` now refuse to close an issue that belongs on the Asana board while it has no card
yet, so the card is made before the merge instead of the next session opening on a session-check error.
In this repo a change to the BWJ extension counts as belonging on the board, because the backstop labels
those issues only after the PR opens
([#5176](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5176)).

**Score:** 2

#### What makes this deploy extra special

Whoever runs `dkj-repo-workflow-bwj` is stopped at the ship, with the way through, when an issue on the
board's label has no card yet; the card no longer arrives after the work is done.

**Score:** 2

#### Pull Request

A ship that closes a bwj issue with no Asana card is refused before the merge

