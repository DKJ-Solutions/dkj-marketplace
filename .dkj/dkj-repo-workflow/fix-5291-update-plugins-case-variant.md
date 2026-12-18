## fix/5291-update-plugins-case-variant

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

#5291: `update-plugins` matches a checkout's install records case-insensitively, but the CLI matches the
working directory case-sensitively. Where this checkout's only project record spells its path in other
letter case, `claude plugin update --scope project` therefore moved ANOTHER checkout's project record under
a success line. Fix: hold that call, and let the existing second look (#5095) judge the held plugin against
the clone. It counts as current where it already is, and otherwise it is `[STUCK]` with #5267's repair.

### CREATE

- [x] `update-plugins.ps1` (plugin copy and its `scripts/task/` mirror): `Get-CaseVariantRecords`,
  `Test-CaseVariantOnly` and `Write-CaseVariantRepair`. Step 2 does not run an `update` at a path-bound scope
  whose records for this checkout all differ from its path only in case. A held sibling scope prints its
  repair and counts as failed. `-DryRun` prints the held call as a comment. The second look counts a held,
  current plugin as already current, and reports a held one that is behind or unreadable as `[STUCK]`. The
  #5267 repair block now has one writer.

### TEST

- [x] `update-plugins.tests.ps1`: case 42 asserts the update is not run and both the held line and the
  `[STUCK]` line say why; 42a asserts `-DryRun` comments the held call out; 42c asserts a checkout with both
  spellings recorded still runs the update; 43 asserts a held, current plugin is counted current without a
  call. 298 pass, 0 fail.

### DEPLOY: fix/5291-update-plugins-case-variant

**`update-plugins` no longer moves another checkout's plugin record while reporting success for this one**
([#5291](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5291)). Where a checkout's only project
record spells its path in other letter case (`...\bwj-development\<repo>` for `...\BWJ-Development\<repo>`),
the CLI could not find it from the real path and updated a different checkout's record instead, under an
`updated ... for scope project` line. That call is now held. The run then either counts the plugin as
current, or reports it `[STUCK]` with the uninstall-from-the-record's-spelling repair it already printed.
Measured in an `-AllCheckouts` run after the v8.19.0 cut, which moved three of another store checkout's
records.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

update-plugins: skip the project update when only a case-variant record exists
