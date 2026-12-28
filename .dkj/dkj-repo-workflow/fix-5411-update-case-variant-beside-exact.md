## fix/5411-update-case-variant-beside-exact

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

Issue #5411 (inbound): a checkout with project records under two case spellings of its path had only the exact
spelling's records moved, and the run ended `0 failed`. Verified in the code: with an exact record present,
`Test-CaseVariantOnly` is false, the update runs once from the exact spelling, the CLI (case-sensitive) moves only
that record, and the #5095 second look asks the case-insensitive resolver, which finds the current one.

### CREATE

- [x] Step 2 runs the same `claude plugin update` once more from each variant spelling (working directory set to it), for targets and siblings; a failed call counts.
- [x] A variant look after the loop re-reads the install administration; a variant record still behind the clone is a `[STUCK]` line with #5267's repair, and fails the run.
- [x] `-DryRun` prints each variant call as a pasteable `Set-Location` / update / `Set-Location` back triple.
- [x] Both copies of `update-plugins.ps1` byte-identical.
- [x] The new call site audited and the bounded `Invoke-NativeCapture` count in `native-capture.tests.ps1` moved 155 -> 156 with its audit line (the first gate run caught it), then 156 -> 157 when #5427 landed its own site on the trunk first.

### TEST

- [x] New test 42d in `update-plugins.tests.ps1`: two update calls, the second from the variant directory, `[STUCK] ... (#5411)` and exit 1 while the variant is behind, the `-DryRun` triple; 42c still holds nothing as `(#5291)`. Suite: 320 pass, 0 fail.
- [x] Measured on this machine: a process started from a lower-cased spelling of a path sees that spelling as its working directory (Node, the CLI's runtime), so the variant call reaches the variant record. Only `cmd`'s `%CD%` canonicalises the case.
- [x] Diff reviewed: `$stuckCount` feeds `$totalFailures`, so `-AllCheckouts` can no longer end `0 failed` with a spelling behind; the variant-only case (#5291) is untouched.

### DEPLOY: fix/5411-update-case-variant-beside-exact

`update-plugins` now updates a checkout's plugins under every spelling of its path the install records hold. Where a
checkout has project records under both its exact path and a spelling that differs only in letter case, the second
set used to stay on the old version while the run reported `0 failed`. Now it is updated from its own spelling, and
a record still behind afterwards is a `[STUCK]` line with the repair, and counts as a failure.

**Score:** 2

#### What makes this deploy extra special

A session started from the other spelling of a folder no longer quietly loads last release's plugins after
`update-plugins -AllCheckouts` said everything moved.

**Score:** 2

#### Pull Request

update-plugins: a case-spelled record beside the exact one is updated too, and judged

