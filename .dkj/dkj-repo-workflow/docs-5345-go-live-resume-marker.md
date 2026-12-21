## docs/5345-go-live-resume-marker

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

#5345, narrowed by its reporter after a real run: go-live (v8.20.0) already prints the resume line
with the app switch and tells the person to add the marker, so script and guard agree. Only the
wording that reads as "the line runs as printed" is stale.

### CREATE

- [x] `skills/go-live/SKILL.md` (bwj extension): the resume paragraph says the line carries
  `-AppDeploy`/`-SkipAppDeploy`, is printed without a marker, and the person adds the repo's
  live-push marker before running it, since `guard-live-theme` rule 6 refuses it otherwise; the
  "What is tested" line says the same.
- [x] `scripts/tests/bwj-go-live.tests.ps1`: the header describes the resume line the same way. No
  assert changes; the asserts already pin a marker-less line with the switch.

### TEST

- [x] Wording only; the suite runs under ship-pr's gate.

### DEPLOY: docs/5345-go-live-resume-marker

The go-live skill page now says that the resume line go-live prints after a stop needs the person's
live-push marker added before it runs. `guard-live-theme` refuses it without one, and the old wording,
"without the marker", read as though the line ran as printed (#5345).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the wording fix.

**Score:** N/A

#### Pull Request

go-live: the resume line is the person's to mark, as the guard requires

