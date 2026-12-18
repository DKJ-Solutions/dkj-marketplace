## fix/5280-refuse-second-asana-task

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

#5275 was mirrored to two Asana tasks twelve seconds apart, and nothing in report-issue refused the
second. `guard-asana-mirror` already reads every cited issue on each create-task call, so it takes the
body in the same read and refuses where a marker already names a task.

### CREATE

- [x] `asana-mirror-gate.ps1`: `ConvertFrom-GhIssueTaskMarkers`, the body's task GIDs or `$null` when unread
- [x] `guard-asana-mirror.ps1`: one `gh issue view --json labels,body` read, a refusal for an issue already linked
- [x] `report-issue` step 2: one issue, one task; read the body before creating
- [x] tests in `guard-asana-mirror.tests.ps1`: the parser on the measured body, empty vs unknown, and the hook's read

### TEST

- [x] Victor's code review and Sebastian's security review on the diff; `ship-pr`'s gate runs the suite

### DEPLOY: fix/5280-refuse-second-asana-task

`guard-asana-mirror` now refuses an Asana create-task call for a GitHub issue whose body already links a
task (an `asana-task` marker), and `report-issue` step 2 says to use that task instead (#5280). One issue
was mirrored twice on December 18, 2026, and then neither its go-live block nor its merge would run
until a card was removed by hand.

**Score:** 2

#### What makes this deploy extra special

A store session can no longer give one issue two Asana cards, which left the issue unshippable.

**Score:** 2

#### Pull Request

guard-asana-mirror refuses a second Asana task for an issue that already links one

