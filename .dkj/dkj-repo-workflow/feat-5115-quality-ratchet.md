## feat/5115-quality-ratchet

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

Issue #5115: let a consumer hold a counted check of its own product to a committed per-file baseline
that may only go down, enforced by the existing lint gate rather than a new one.

### CREATE

- [x] `scripts/lib/quality-ratchet-lib.ps1`: the `Get-QualityRatchets` seam, the `<path><TAB><count>`
  format, the JSON baseline (schema 1, sorted keys, LF) and the rise/fall comparison
- [x] `scripts/lint/check-quality-ratchet.ps1`: runs each check; `-Record` lowers only, `-Raise -Reason`
  is the one loosening
- [x] Wired into the lint gate (`gate-lib` `Invoke-WorkflowGates`, after the lint script passes) and into
  `live-preflight`'s gates step (through the consumer's `plugin-scripts.ps1` forwarder)
- [x] Registry entries, the `decide` contract record, the blueprint rebuilt, and this repo's own answer `@()`
- [x] Documented on `CONTRIBUTING-portable.md`, `ADOPTION.md` and the scripts README

### TEST

- [x] `scripts/tests/quality-ratchet.tests.ps1`: 58 asserts covering both ways a ratchet can fail (too loose,
  too tight), run end to end against a fixture repo
- [x] Review fixes. Only an exit in `ExitCodes` (default 0) counts as a measurement, so a counter that dies
  halfway is no longer read as a fall. A malformed baseline is reported as unreadable instead of throwing.
  Paths compare ordinally and absolute paths are refused. The ratchet also runs where the repo has no lint
  script, and fails closed when the script is missing. The repo root reaches the child through the
  environment, not the command text. A hand-raised baseline in a PR is filed as #5125.

### DEPLOY: feat/5115-quality-ratchet

A repo can now hold a counted check of its own product to a baseline that may only go down (#5115).
Declare it in the new optional `Get-QualityRatchets` in `scripts/repo-config.ps1`: a command that prints
one `<path><TAB><count>` line per file, and a committed baseline file. The lint gate then fails any file
whose count rises, while a file that falls passes and invites `check-quality-ratchet.ps1 -Record` to lock
the gain in. It runs after your lint script in `open-pr`, `-GatesOnly` and `cut-release`, and in
`live-preflight`. CI needs one step of your own beside the lint script. A repo that declares nothing pays
nothing, and `script-contract-sessioncheck` lists the seam as unanswered until you define it,
`return @()` included. The setup is on [`CONTRIBUTING-portable.md`](../../plugins/dkj-repo-workflow/CONTRIBUTING-portable.md).

**Score:** 3

#### What makes this deploy extra special

A store whose only product check is theme-check, pass or fail, can stop warnings from piling up under a
green gate: existing debt shrinks at its own pace, and new debt is refused at the PR that writes it.

**Score:** 3

#### Pull Request

Quality ratchet: a consumer's counted check held to a baseline that may only go down

