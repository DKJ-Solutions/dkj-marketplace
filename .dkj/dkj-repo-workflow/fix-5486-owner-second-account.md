## fix/5486-owner-second-account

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

Decided by the owner on #5486 (2026-12-29): name the second account in the repo facts. The author check in
`github-issues-sweep-decisions` stays as it is.

### CREATE

- [x] Name `davekokbwj` as Dave's second account in the owners paragraph of `.claude/rules/this-repo.md`.

### TEST

- [x] Read against the skill's step 1: a record counts when its author is an owner's account the repo facts name.
  This is prose with no script behind it, so there is nothing to automate.

### DEPLOY: fix/5486-owner-second-account

The repo facts now name `davekokbwj` as Dave's second account, so a decision or a `Not now` recorded from it counts as
the owner's. A `github-issues-sweep-decisions` pass under `DaveKJohn` ignored such a record and asked again (#5486).

**Score:** 2

#### What makes this deploy extra special

This names an owner account of this repo alone; no subscriber sees it.

**Score:** N/A

#### Pull Request

The repo facts name davekokbwj as Dave's second account

