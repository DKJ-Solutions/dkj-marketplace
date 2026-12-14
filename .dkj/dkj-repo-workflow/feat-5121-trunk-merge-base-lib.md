## feat/5121-trunk-merge-base-lib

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

### CREATE

- [x] New leaf lib `scripts/lib/trunk-base-lib.ps1` with `Resolve-TrunkMergeBase` (#5121): the trunk seam, `origin/<trunk>` then `<trunk>`, first existing ref wins, then the merge-base.
- [x] `Get-GateChangedPaths` (gate-lib) and `Get-SecretScanBase` (secret-scan-lib) call it; their return shapes and Reason wording are unchanged.
- [x] Registry row in `shared-scripts-lib.ps1`, README row, mirrors rebuilt with `build-shared-scripts.ps1`.

### TEST

- [x] `secret-scan.tests.ps1` gains a `Resolve-TrunkMergeBase` case (local fallback, origin preferred, named trunk missing, unrelated origin gives no fallback): 70 passed.
- [x] `affected-suites.tests.ps1` (Get-GateChangedPaths): 211 passed. `check-plugin-integrity.ps1`: 0 errors. `script-contract.tests.ps1`: 460 passed.

### DEPLOY: feat/5121-trunk-merge-base-lib

The secret scan and the affected-suite selection now find the branch's merge-base with the trunk through one shared helper, `Resolve-TrunkMergeBase` in the new `scripts/lib/trunk-base-lib.ps1`, instead of two copies of the same rule that could drift apart. Behaviour is unchanged. The failure it prevents has not happened yet: a fix to one copy (a new trunk seam, a changed fallback) missing the other, so the secret scan would scan a different range than the suite selection measures.

**Score:** 1

#### What makes this deploy extra special

Nothing a consumer notices: the gates resolve the same base as before.

**Score:** N/A

#### Pull Request

One shared trunk merge-base helper for gate-lib and secret-scan-lib

