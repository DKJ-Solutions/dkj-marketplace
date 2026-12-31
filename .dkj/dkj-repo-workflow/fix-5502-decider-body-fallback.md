## fix/5502-decider-body-fallback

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

Issue #5502: `Get-ParkDecider` falls back to the issue body, but no caller ever passes one. The issue offers two
repairs: fetch the body and its author's association, or drop the fallback. Dropped, because every page that
describes a decider names the parking comment as its carrier, and no issue in this tracker used the body as one.

### CREATE

- [x] Remove the body fallback and its description from `Get-ParkDecider` and `Get-SweepCandidates`
- [x] Say in `parking.md` that the body is not read, and what to do instead

### TEST

- [x] `claim-issue.tests.ps1`: the fallback's asserts replaced by one on the `-Candidates` reading; suite green

### DEPLOY: fix/5502-decider-body-fallback

`Get-ParkDecider` no longer claims to read a decider from the issue body, which no caller ever gave it.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

A decider is read from parking comments only, never from the issue body
