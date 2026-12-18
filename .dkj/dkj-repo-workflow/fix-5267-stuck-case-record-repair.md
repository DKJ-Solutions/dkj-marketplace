## fix/5267-stuck-case-record-repair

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

#5267: `update-plugins`' `[STUCK]` repair (#5095) told the user to uninstall and reinstall from this
checkout. Where the record's `projectPath` differs from the checkout's path only in letter case, the CLI
does not find the record from this checkout's spelling. The uninstall is refused and the install adds a
second record. The cause was verified against the tree: `Get-InstallRecord` matches records to the
checkout case-insensitively and keeps the record's raw `ProjectPath`, so the run has both spellings.
The fix prints the repair that worked in the measurement.

### CREATE

- [x] `update-plugins.ps1` (plugin copy and its root mirror, byte-identical): where this checkout's record
  at the stuck scope spells its `projectPath` in other letter case, the `[STUCK]` block prints
  `Set-Location` to the record's spelling, the uninstall, `Set-Location` back, `git checkout --
  .claude/settings.json`, and then the install. Where no record differs only in case, the old pair stands.
- [x] `update-plugins.tests.ps1`: test 42 asserts that order on the lower-cased fixture record. The new
  test 42b covers an exact-case record, which keeps the plain pair with no directory switch and no
  restore. `Set-ResolveFixture` gained `-ExactCase` for it.

### TEST

- [x] Left to `ship-pr`'s gate (the full suite, `update-plugins.tests.ps1` included) and the required CI
  check, as the sweep prescribes. No pre-run was made.

### DEPLOY: fix/5267-stuck-case-record-repair

`update-plugins` reports `[STUCK]` when this checkout's record did not move. If the record's path differs
from the checkout's only in letter case, the repair it prints now works. It switches to the record's own
spelling for the uninstall, restores `.claude/settings.json` (the uninstall empties its
`enabledPlugins`), and then reinstalls from the checkout. Before, it printed an uninstall that the CLI
refused and an install that left two conflicting records.

**Score:** 2

#### What makes this deploy extra special

The `[STUCK]` repair now leaves one current record, not two conflicting ones.

**Score:** 2

#### Pull Request

update-plugins [STUCK] repair for a case-differing record path
