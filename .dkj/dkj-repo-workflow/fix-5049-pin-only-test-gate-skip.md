## fix/5049-pin-only-test-gate-skip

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

Owner's decision on #5049: option (a), a path-bounded exception in `Get-AffectedSuiteSelection`. A diff
that is only `ref:` pin lines in `.github/workflows/*.yml` plus the branch document skips the local
test gate, and the lint gate still runs. Any other path or line brings back the full gate. Opt-in by
parameter, so CI's own selection (`Get-StaticAssetSuiteSelection`) never takes it.

### CREATE

- [x] `Get-GateChangedPaths` returns `MergeBase`; new `Get-PinOnlyVerdict` proves a pin-only diff (both gate-lib copies, byte-identical)
- [x] `Get-AffectedSuiteSelection -PinDiffBase` returns `PinOnly` with no suite when that verdict is proven; `Invoke-WorkflowGates` passes it and prints the skip, recording no gate evidence
- [x] `affected-suites.tests.ps1` section 10: the proven case and each refusal (no `-PinDiffBase`, empty merge-base, another changed line, a stray path, a new workflow, unequal counts, a lib beside the pin), and CI's lib never passing `-PinDiffBase`

### TEST

- [x] `affected-suites.tests.ps1` standalone: 211 pass, 0 fail; `check-plugin-integrity.ps1`: 0 errors. The full gate is ship-pr's.

### DEPLOY: fix/5049-pin-only-test-gate-skip

The local test gate in `open-pr` and `ship-pr` no longer runs every suite for a branch that only
moves `ref:` pins in CI workflow files, plus its branch document (#5049). `update-plugins
-AllCheckouts` makes exactly that branch when it moves the Asana scripts pin, and it paid the full pool
for it (231 suites in the source repo). The lint gate still runs, and CI still runs every suite before
the merge. Any other changed path or line brings the full gate back.

**Score:** 2

#### What makes this deploy extra special

A maintainer running `update-plugins -AllCheckouts` after a release stops waiting minutes per checkout
on a gate that could not fail, in repos where the gate selects suites.

**Score:** 2

#### Pull Request

fix: a ref-pin-only branch skips the local test gate

