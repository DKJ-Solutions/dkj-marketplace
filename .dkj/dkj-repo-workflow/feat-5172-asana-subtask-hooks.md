## feat/5172-asana-subtask-hooks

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

Two context hooks so a session reads a task's subtasks before scoping it or completing it (#5172):
one script, `asana-subtask-context.ps1` in `dkj-repo-workflow-bwj`, registered PostToolUse on
`get_tasks` and PreToolUse on `update_tasks`; never blocks. Plus one line in `WORKFLOW-portable.md`.

### CREATE

- [x] `hooks/asana-subtask-context.ps1` and its two `hooks.json` entries
- [x] `WORKFLOW-portable.md` chapter 8: a card's subtasks are part of its scope
- [x] the extension README names the hook (ten hooks -> eleven)

### TEST

- [x] `scripts/tests/asana-subtask-context.tests.ps1`: 32 passed -- the context on `get_tasks` and on a
      completing `update_tasks`, silence on `get_task`, a reopen, a rename, a value only starting with true and a null input; a batch with one completion, a BOM-led payload, and the
      matchers
- [x] `guard-asana-mirror.tests.ps1` still green (86 passed) beside the new `hooks.json` entries

### DEPLOY: feat/5172-asana-subtask-hooks

A session that lists Asana tasks with `get_tasks` is now told that the listing shows no subtasks, and
one that completes a task is asked first whether every subtask is done. The new hook
`asana-subtask-context` in `dkj-repo-workflow-bwj` adds that context and never blocks. It answers a
measured case in which a session built from a parent's notes alone and closed two parents with five
subtasks still open
([#5172](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5172)).

**Score:** 2

#### What makes this deploy extra special

Whoever runs `dkj-repo-workflow-bwj` sees the subtask reminder in their sessions after the next plugin
update, at the two moments a task's subtasks were measured being missed. Nothing to configure, and it
never stops a call.

**Score:** 2

#### Pull Request

Asana subtask hooks: read a task's subtasks before scoping or completing it

