## fix/sweep-takes-all-issues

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

The owner (Maikel, December 14, 2026) wants a sweep to take every open issue, whoever's session filed it.
The script default already does: `claim-issue.ps1 -Candidates` filters on author only when `-Author` is
passed (#4337). What narrowed a sweep was the steer. `open-issues-sessioncheck` said *"sweep only your own
with ... -Author @me"*, and the sweep skill's step 1 presented it as the norm for a shared tracker, so a
session added the filter by itself and skipped seven workable issues filed by the other owner's sessions.
This branch rewords both into an opt-in narrowing. `-Author` itself is unchanged.

### CREATE

- [x] `check-open-issues.ps1` (plugin copy and its `scripts/` mirror): the `[OPEN]` hint and the docstring now say the sweep takes every open issue, and that `-Author @me` only narrows it
- [x] `open-issues-gate.tests.ps1`: pins the new hint and that the old steer is gone
- [x] `github-issues-sweep/SKILL.md` step 1: run without `-Author`; `-Author @me` only on request, never the default

### TEST

- [x] The gate in `ship-pr` runs `open-issues-gate.tests.ps1` and the script-contract check on the two copies

### DEPLOY: fix/sweep-takes-all-issues

The sweep and its session check no longer steer a session to `-Author @me`. They say a sweep takes every
open issue whoever filed it, and that `-Author @me` only narrows it when somebody asks for that. The
filter itself is unchanged (#4337). The claim marker is what keeps two sweeps apart, not the author.

**Score:** 2

#### What makes this deploy extra special

In a tracker two people share, a sweep now picks up the other person's open issues too, rather than
skipping them as `not authored by` because the session check pointed it at `-Author @me`.

**Score:** 3

#### Pull Request

Sweep: steer to every open issue, -Author @me only as an opt-in narrowing

