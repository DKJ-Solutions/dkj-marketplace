## fix/5292-case-variant-uninstall-restore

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

#5292: on Windows a checkout can hold one install record per letter-case spelling of its path. Removing
the stale one with the uninstall also drops the plugin's key from that folder's committed
`.claude/settings.json`, which the surviving record still relies on. No lane reports the duplicate, and
`check-consumers`' `[ERROR]` names no route. Lane 11's #5286 lines are deliberately left alone: they
uninstall a RETIRED name, where dropping the key is the intended effect, so a restore there would be wrong.

### CREATE

- [x] `tidy-lib.ps1` (with its mirror): `Get-OnDiskSpelling` and `Get-CaseVariantDuplicateRecords`. A
  duplicate is a record whose spelling differs from the one on disk, in a group where another record
  matches that spelling exactly.
- [x] `tidy-machine.ps1` (with its mirror): lane 14 reports each duplicate. It hands over the run-from-the-record's-spelling
  uninstall, then a `cd` back and `git checkout -- .claude/settings.json`. It reports only.
- [x] `check-consumers.ps1`: the disagreeing-records `[ERROR]` names lane 14 and the restore.
- [x] `tidy-machine` SKILL page: row 14, a lane 14 section, and the lane counts.

### TEST

- [x] `tidy-lib.tests.ps1` section 6d: duplicate found with its kept spelling; none for one spelling, an
  unknown or unmatched on-disk spelling, another id or scope, or a path-less record; `Get-OnDiskSpelling`
  on a mixed-case temp folder. 165 pass, 0 fail. Lane 14 run on this machine: `None.` (the measured
  duplicates were already removed by hand).

### DEPLOY: fix/5292-case-variant-uninstall-restore

**`tidy-machine` reports a checkout recorded under two letter-case spellings, with a repair that no longer
empties its committed settings** ([#5292](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5292)).
New lane 14 names each stale case-variant install record, such as `...\bwj-development\<repo>` beside
`...\BWJ-Development\<repo>`, and hands over its repair:

1. Uninstall from the record's own spelling.
2. Go back, and restore `.claude/settings.json` with `git checkout`, because the uninstall also drops the plugin from that file's
   `enabledPlugins`.

The consumer check's "records disagree" `[ERROR]` now points at that lane. Before, it named no route at
all, and following the documented uninstall left a consumer with `"enabledPlugins": {}`.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Case-variant record removal: print the settings.json restore, name the route, give it a lane

