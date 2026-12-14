## feat/5125-ratchet-raise-marker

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

Compare each ratchet baseline with its trunk version and refuse a raised ceiling that carries no new reason written by -Raise.

### CREATE

- [x] `quality-ratchet-lib.ps1`: `-Raise` writes its reason into the baseline as `"raised"`; `ConvertFrom-RatchetBaselineText` parses a baseline from text (a git ref's too); `Get-RatchetCeilingVerdict` holds a baseline against the trunk's (adopted / held / raised / unrecorded).
- [x] `check-quality-ratchet.ps1`: a bare run reads each baseline at the merge-base with the trunk (`Resolve-TrunkMergeBase` from #5121, `Get-GitFileTextAtRef`) and fails a ceiling raised without a new reason; no trunk is one `[NOTE]` line. A lower-only `-Record` keeps the reason.
- [x] Review fixes (Sebastian, Victor): the trunk baseline is parsed without `-Check`, so renaming the check cannot skip the comparison; with no trunk in CI (`CI=true`) the run fails closed; a BOM in front of a baseline is stripped; `-Raise` warns when its reason is the one already there.
- [x] Plugin mirrors synced; `CONTRIBUTING-portable.md` documents the trunk comparison.

### TEST

- [x] `scripts/tests/quality-ratchet.tests.ps1`: 82 passed, 0 failed, with and without `CI=true` in the environment -- new unit asserts on the `raised` round trip and every verdict, and an end-to-end run in a real git fixture: a hand-raised ceiling fails, `-Raise -Reason` passes and prints its reason, a lower-only record keeps it, and a later hand edit reusing the trunk's reason fails.
### DEPLOY: feat/5125-ratchet-raise-marker

A quality-ratchet baseline edited upward by hand in a pull request no longer passes the gate. The ratchet now holds each baseline against its version on the trunk, and a ceiling that rose there passes only when the baseline carries a new `"raised"` reason, which `check-quality-ratchet.ps1 -Raise -Reason '<why>'` writes. A checkout with no trunk to compare with says so in one `[NOTE]` line and judges the counts alone, and in CI that case fails, so a ratchet CI step needs `fetch-depth: 0` ([#5125](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5125)).

Closes a hole found in the security review of #5115 before any repo adopted a ratchet; nobody notices it unless they try to loosen a ceiling by hand.
**Score:** 1

#### What makes this deploy extra special

A consumer that adopts the ratchet gets a ceiling that can only go up with a reason in the diff; until then they see nothing.
**Score:** 1

#### Pull Request

Quality ratchet: a raised ceiling needs a recorded reason

