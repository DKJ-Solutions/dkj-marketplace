## fix/5070-disarm-before-refusal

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

#5070, verified by reading: `ship-pr.ps1` runs under `$ErrorActionPreference = 'Stop'`, so each
`Write-Error` ends the run in its trap. Every call written beneath one never runs. Victor's review of #5067
found it. The issue named three sites, and a fourth turned up in the reading: GitHub's 4xx merge refusal,
whose pin hint was dead as well.

### CREATE

- [x] `ship-pr.ps1` (both twins): the disarm, with its comment, moved ahead of the `Write-Error` at the stale-CI, step-list and DEPLOY-lock refusals
- [x] The 4xx merge refusal: the pin hint and the disarm moved ahead of its `Write-Error`

### TEST

- [x] `merge-on-green-lib.tests.ps1`: a parser walk asserts that no disarm follows a `Write-Error` in its own block, and that the walk finds the four calls. It fails on the old code at exactly lines 3435, 3921, 4023 and 4147, and the suite is green on the fix (455 asserts).

### DEPLOY: fix/5070-disarm-before-refusal

A pull request armed for merge-on-green is now actually disarmed when `ship-pr` refuses it on a
judgement about the branch: the step-list gate, the DEPLOY lock, a required check with no Actions run
behind it, or GitHub refusing the merge. Until now the disarm sat after the refusal's `Write-Error`, which
`ship-pr`'s `'Stop'` makes terminating, so it never ran. The PR stayed armed and could starve the armed
PRs above it. The pin hint on a refused merge now prints too (#5070).

**Score:** 2

#### What makes this deploy extra special

A parser assert keeps a disarm from being written beneath a refusal again.

**Score:** 1

#### Pull Request

ship-pr disarms merge-on-green before a branch-judgement refusal, not after it

