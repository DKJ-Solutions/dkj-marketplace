## feat/5131-ratchet-dropped-check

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

A ratchet removed from `Get-QualityRatchets` must leave a reason in the diff, the same bar a raise meets:
its trunk baseline is rewritten as a tombstone carrying `"dropped": "<reason>"`. No owner word beyond the
normal PR. The gate callers that skip an empty seam are #5134.

### CREATE

- [x] `quality-ratchet-lib.ps1`: `"dropped"` in the baseline format, `Get-RatchetOrphans`, `Get-RatchetDroppedVerdict`
- [x] `check-quality-ratchet.ps1`: `-Drop -Reason`, the dropped judgement on a bare run (also with no ratchet declared)
- [x] plugin mirrors copied; one sentence in `CONTRIBUTING-portable.md`

### TEST

- [x] `quality-ratchet.tests.ps1`: verdict cases plus end to end -- a dropped ratchet fails, the last one dropped fails, `-Drop` makes it pass, a trunk tombstone may be deleted, `-Drop` without `-Reason` is refused (148 passed)

### DEPLOY: feat/5131-ratchet-dropped-check

Removing a check from `Get-QualityRatchets` no longer drops its ceiling silently. `check-quality-ratchet.ps1` fails on a trunk baseline that no declared ratchet reads any more, even when it was the last one, unless the branch turns it into a tombstone with `-Drop -Reason '<why>'`, which writes the reason into the file ([#5131](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5131)).

Closes the last loophole after #5125 and #5129. No repo has adopted a ratchet yet, so this only matters to someone who tries to stop holding a check without saying why.
**Score:** 1

#### What makes this deploy extra special

A consumer can still retire a check it no longer wants; the one thing it owes is a sentence in the diff.
**Score:** 1

#### Pull Request

Quality ratchet: a dropped check needs a recorded reason

