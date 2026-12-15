## fix/5185-sweep-decisions-not-now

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

A Not-now answer leaves a record comment on the issue; the next pass skips an issue whose newest comment is such a record, written by the session's or an owner's account; and a second Not-now asks what the issue really waits on and re-parks it under that label.

### CREATE

- [x] `github-issues-sweep-decisions` step 3: a Not-now is recorded on the issue as a one-line comment
- [x] Step 1: an issue whose newest comment is a Not-now record is skipped and listed as deferred
- [x] Step 3: a second Not-now asks what the issue waits on and re-parks it under that `awaiting-*` label
- [x] Step 4 close-out names the re-parked and deferred issues; step 1's check count corrected (five, not three)
- [x] Review: a Not-now record counts only when its author is the session's or an owner's account (a public tracker lets anybody post the fixed format); copy-edit fixes

### TEST

Docs-only change to one skill page; the lint and test gates run through `open-pr`.

### DEPLOY: fix/5185-sweep-decisions-not-now

`github-issues-sweep-decisions` now records a **Not now** answer on the issue, skips that issue on the next
pass until its thread moves, and on a second Not-now asks what the issue really waits on and re-parks it
under that label, so the owner is no longer asked the same decision on every pass
([`github-issues-sweep-decisions`](../../plugins/dkj-repo-workflow/skills/github-issues-sweep-decisions/SKILL.md), [#5185](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5185)).

**Score:** 3

#### What makes this deploy extra special

An owner who runs the decisions sweep is no longer asked again about an issue they already deferred, and an
issue deferred twice moves to the label it actually waits on.

**Score:** 3

#### Pull Request

github-issues-sweep-decisions records a Not-now and re-parks a repeated one

