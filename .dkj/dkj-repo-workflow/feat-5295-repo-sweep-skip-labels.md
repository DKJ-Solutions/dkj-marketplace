## feat/5295-repo-sweep-skip-labels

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

Inbound #5295: `claim-issue`'s default skip list is hardcoded and `-SkipLabel` replaces it, so a consumer
with a non-development queue label (`robot` in the robot queue repo) could hold those issues out only one
number at a time. Add an optional repo-config seam whose labels are ADDED to the defaults.

### CREATE

- [x] `Get-SweepSkipLabels`, an optional seam in `scripts/repo-config.ps1`, read once with the other seams (the repo-config read moved above the default list) in its own try/catch
- [x] `Merge-SweepSkipLabels` in `claim-issue-lib.ps1`: defaults first, repo labels trimmed, empties dropped, case-insensitive de-duplication
- [x] contract record (`Adopt = 'copy'`, so an unanswered repo is not rolled up), config blueprint regenerated, CONTRIBUTING-portable bullet, one clause in `github-issues-sweep` step 1
- [x] repo-root mirrors of `claim-issue.ps1`, `claim-issue-lib.ps1` and `script-contract-lib.ps1` kept identical

### TEST

- [x] `claim-issue.tests.ps1`: 849 passed, 0 failed (repo label on both routes, `robot` reads `skipped`, explicit `-SkipLabel` replaces, merge normalisation, `-Park` still refuses a non-`awaiting-*` name, config read once and before the default list)
- [x] `script-contract.tests.ps1`: 461 pass, 0 fail (counts raised by the one new optional seam)
- [x] `config-blueprint.tests.ps1`: 247 pass, 0 fail (undeclared-seam count raised to eight -- this repo keeps no queue label)
- [x] review (taken over from the sweep by davekokbwj): Victor, Sebastian clean; Edith's two copy fixes applied (claim-issue SKILL.md names the seam, DEPLOY wording)

### DEPLOY: feat/5295-repo-sweep-skip-labels

A repo can now add its own labels to the sweep's skip list: `Get-SweepSkipLabels` in
`scripts/repo-config.ps1` returns label names that `claim-issue` adds to its default parking labels on
`-Candidates` and on a single-issue claim, so a sweep reads such issues as `skipped` instead of `free` and a
single-issue claim warns that they are parked. An explicit
`-SkipLabel` still replaces the whole list, and `-Park` still takes only `awaiting-*` names.

Inside this repo: one more optional record in the script contract and the config blueprint.

**Score:** 2

#### What makes this deploy extra special

A repo that keeps a queue of non-development issues (a robot's instructions, say) declares its label once,
and no sweep takes those issues away from the machine that answers them. A repo that never states the seam
keeps exactly the skip list it had.

**Score:** 3

#### Pull Request

A repo adds its own labels to the sweep's default skip list

