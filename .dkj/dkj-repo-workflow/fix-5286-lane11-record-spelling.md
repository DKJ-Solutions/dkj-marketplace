## fix/5286-lane11-record-spelling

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

Inbound #5286: lane 11 judged "is this record this checkout?" case-insensitively, which is right for
the folder, but `claude plugin uninstall` matches `projectPath` case-sensitively (and against
`CLAUDE_PROJECT_DIR`). So a record spelled `BWJ-Development` for a checkout on disk as `bwj-development`
got an uninstall that answered "not installed in project scope". The repair prints the run-from lines in
the record's own spelling whenever that spelling differs, this checkout included.

### CREATE

- [x] `Test-RecordSpellingDiffers` in `tidy-lib.ps1` (and its plugin mirror): a case-sensitive compare
  with separators folded
- [x] Lane 11 in `tidy-machine.ps1` (and its mirror) prints `cd <record spelling>` and the
  `CLAUDE_PROJECT_DIR` line before the uninstall, whenever the spelling differs or the record is elsewhere
- [x] The `tidy-machine` skill page names the rule

### TEST

- [x] `tidy-lib.tests.ps1` section 6c: a case-only difference counts, separators are folded, another
  folder and an empty side differ, and lane 11 asks the question (149 passed, 0 failed)

### DEPLOY: fix/5286-lane11-record-spelling

`tidy-machine`'s lane 11 now hands over a retired-name uninstall with a `cd` to the record's own spelling
and the `CLAUDE_PROJECT_DIR` line to set alongside it, whenever that spelling differs from the checkout's,
a case-only difference included (#5286). The CLI matches the record case-sensitively, so the line it
printed before failed with "not installed in project scope" for a checkout spelled `bwj-development`
on disk but `BWJ-Development` in the record.

**Score:** 2

#### What makes this deploy extra special

The uninstall `tidy-machine` hands over for a retired plugin name now works the first time, even when
the folder's capitals differ from how the record spells it.

**Score:** 2

#### Pull Request

tidy-machine lane 11 hands over the run-from lines in the record's own spelling
