## fix/5129-ratchet-moved-baseline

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

A PR that moves a ratchet's Baseline path no longer reads as an adoption; the trunk's baseline under the old path is the comparison.

### CREATE

- [x] `check-quality-ratchet.ps1` finds the trunk's baselines by content (`git grep` at the merge-base, each hit parsed) and, where the trunk has no file at a ratchet's own path, holds it against every trunk baseline with its check name, wherever it stands; a new baseline beside a trunk baseline whose check name no ratchet carries any more needs a new `raised` reason. The scan runs only when a ratchet has no trunk file at its own path.
- [x] `quality-ratchet-lib.ps1`: `Find-RatchetTrunkCounterpart`, `Get-RatchetMovedVerdict`, `Get-RatchetUnclaimedVerdict`, and the parsed baseline carries its `Check` name. Plugin mirrors synced.
- [x] `CONTRIBUTING-portable.md`: the ratchet section says a moved path is not a way round the trunk comparison.

### TEST

- [x] `native-capture.tests.ps1`: the new `git grep` site audited (judged by `Test-NativeExitMeasured` before its exit code) and the bounded-site count moved 147 -> 148; 360 passed, 0 failed.
- [x] `quality-ratchet.tests.ps1`: 109 passed, 0 failed -- a moved path with a hand-raised ceiling fails, a decoy ratchet declared on the old path does not turn the move into an adoption (security review), a new check beside a moved one is a plain adoption (code review), two same-name sources are judged by the strictest, the same ceilings pass, keeping the old file beside the new path fails, moved and renamed fails without a new reason and passes with one, a new check beside an unchanged one is a plain adoption, and `-Check` still counts the skipped ratchets' paths.

### DEPLOY: fix/5129-ratchet-moved-baseline

Moving a quality ratchet's `Baseline` path in `Get-QualityRatchets` no longer gets a hand-raised ceiling past the gate. Where the trunk has no baseline at the new path, `check-quality-ratchet.ps1` finds the trunk's baselines by content and holds the ratchet against the trunk baseline that carries the same check name; a new baseline beside a trunk baseline whose check name no ratchet carries any more (a check moved and renamed) passes only with a new `-Raise -Reason` ([#5129](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5129)).

Closes the other half of the loophole #5125 began to close; no repo had adopted a ratchet yet, and it only matters to someone who tries to loosen a ceiling by moving its file.
**Score:** 1

#### What makes this deploy extra special

A consumer that adopts the ratchet can move its baseline file freely; only a loosening that comes with it needs a reason.
**Score:** 1

#### Pull Request

A moved ratchet baseline is compared with the trunk's old file

