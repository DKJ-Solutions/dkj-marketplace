## feat/5133-fresh-wake-waits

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

Inbound #5133: the fresh-wake rule (#5023) skips a scheduled run when the computer woke less than 15
minutes ago, and a missed task fires right at the wake, so every scheduled run skipped. Replace skip with
wait-and-continue.

### CREATE

- [x] `fresh-wake.md`: the check waits (`Start-Sleep`, chunks of at most 5 minutes) until the computer has
  been awake 15 minutes, then goes on with the normal turn check; never skips on this ground. The why carries
  the consumer measurement.
- [x] The five skills' pointer lines and `hub-findings.md`'s cross-reference say *waits*, not *skips*.

### TEST

- [x] No test or script pins the old wording (`grep` for `skips its turn` and `fresh-wake` under `scripts/`).
  Prose-only change; the gates run in `ship-pr`.

### DEPLOY: feat/5133-fresh-wake-waits

A scheduled lifehub run (`agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`, `ai-radar`) that
starts less than 15 minutes after the computer booted or woke now **waits** until it has been awake 15
minutes and then takes its turn, instead of skipping it ([#5133](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5133)).
A task missed during sleep fires right at the wake, so the skip stopped every scheduled run.

**Score:** 2

#### What makes this deploy extra special

Every scheduled hub routine had stopped running since 8.14.0; this brings them back.

**Score:** 3

#### Pull Request

A scheduled lifehub run waits out a fresh wake instead of skipping

