## feat/5409-closing-writes-no-delete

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

- [x] A new shared page `skills/agenda-sync/closing-writes.md` beside `fresh-wake.md` and
  `hub-findings.md`: the closing step is a plain file edit, never one command with a delete, and a
  temporary folder stays where it is.
- [x] The five unattended routines (`agenda-sync`, `ai-radar`, `close-tasks`, `inbox-sync`,
  `task-phases`) point at it beside their wake-check line, and `fresh-wake.md`'s boundaries name it.

### TEST

Text-only change: one new skill page and six pointer lines. No scripts change. The gates run at `ship-pr`.

### DEPLOY: feat/5409-closing-writes-no-delete

The five unattended lifehub routines (`agenda-sync`, `ai-radar`, `close-tasks`, `inbox-sync`,
`task-phases`) now write their closing step (state, log line, findings) with a plain file edit, never in
one command with a delete, and leave a temporary folder where it is. The rule sits on one shared page,
`agenda-sync/closing-writes.md`.

**Score:** 2

#### What makes this deploy extra special

A scheduled routine in your life hub no longer loses its log line and stays stuck on "busy" because a
cleanup in the same command waited for an approval nobody was there to give.

**Score:** 2

#### Pull Request

Unattended lifehub runs: the closing writes never share a command with a delete

