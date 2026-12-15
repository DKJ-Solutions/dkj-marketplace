## fix/5134-ratchet-runs-on-empty-seam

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

Issue #5134: the gate and live-preflight started `check-quality-ratchet.ps1` only when `Get-QualityRatchets` declared at least one entry, so a dropped LAST ratchet (#5131) passed them silently. Two shapes were weighed. An empty seam alone does not cover a deleted function, because the seam is optional. A trunk-baseline pre-check would copy the script's trunk resolution into both callers. Starting the script on every route costs ~0.9-1.0 s per gate run on an empty seam (measured three times in this repo), against gate runs of minutes, so that is the shape taken.

### CREATE

- [x] `gate-lib.ps1` `$invokeQualityRatchet`: runs the script whenever it exists. Fail-closed on a missing script only where a ratchet is declared.
- [x] `live-preflight.ps1`: resolves the script before the no-gates skip and runs it whenever it resolves. "Could not be found" fails only where a ratchet is declared.
- [x] Prose that stated the old behaviour updated: the script's help, the contract's `Default` (blueprint regenerated) and `CONTRIBUTING-portable.md`. Mirrors regenerated.

### TEST

- [x] `gate-lib.tests.ps1` case 15d-ratchet. An emptied seam and a deleted seam, each with an untombstoned trunk baseline, now fail `Invoke-WorkflowGates`, and a repo with neither still passes. `quality-ratchet`, `script-contract`, `trusted-tree-seam` and `config-blueprint` suites are green. No suite exercises live-preflight's ratchet block, so that route rests on reading the code.

### DEPLOY: fix/5134-ratchet-runs-on-empty-seam

The lint gate (`open-pr`, `ship-pr -GatesOnly`) and `live-preflight` now start the quality ratchet on every run, also when `Get-QualityRatchets` is empty or not defined at all. Dropping the last ratchet without a `-Drop -Reason` tombstone therefore fails those gates as it already failed the script itself (#5131). Previously it passed them silently. A repo that declares no ratchet pays about one second per gate run, and is still never failed for an older plugin copy that lacks the script.

A consumer's maintainer only notices this when they drop their last ratchet without a tombstone, which is exactly the case that used to slip through. It prevents a failure that has not been seen in practice.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Quality ratchet: open-pr and live-preflight start the ratchet when the seam is empty

