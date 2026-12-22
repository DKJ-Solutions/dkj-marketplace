## fix/5382-robot-not-ready-parked-issue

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

#5382: the robot prompt and `asana-intake` disagreed on a card with no issue and a not-ready verdict.
The robot now follows the intake's route (#5275), which report-issue, `WORKFLOW-portable.md` and the
`asana-open-section` / `asana-closed-message` scripts already implement: file the issue parked on the
requester with the `NeedsInfoLabel`, and keep the card in `NeedsInfo`.

### CREATE

- [x] `bwj-asana-sweep.md` step 4: a not-ready card with no issue files a parked issue; a new branch
      for an open issue carrying the `NeedsInfoLabel` (judge readiness again, lift the label when ready).
- [x] Step 2's skip rule names the parked issue; step 6 names the `NeedsInfo` section, not `1. Todo`.

### TEST

- [x] Prose change only; the gates (`ship-pr`) cover links and integrity.

### DEPLOY: fix/5382-robot-not-ready-parked-issue

The robot's round (`bwj-asana-sweep`) now agrees with `asana-intake` on a card that has no issue yet
and is not ready: it files the issue already parked on the requester (the stage map's
`NeedsInfoLabel`), leaves the card in `NeedsInfo`, and posts its question on the card. When the card
comes back with an answer, the round judges readiness again and lifts the label before building
(#5382). Before, the round filed nothing, so the requester's answer had no issue to land on.

**Score:** 2

#### What makes this deploy extra special

A store whose robot round meets a not-ready card now gets a GitHub issue parked on the requester instead
of nothing, the same as an intake run by hand.

**Score:** 2

#### Pull Request

bwj-asana-sweep: a not-ready card with no issue files a parked issue, as asana-intake says

