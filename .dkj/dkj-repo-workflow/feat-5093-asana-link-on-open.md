## feat/5093-asana-link-on-open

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

Issue #5093, decided as shape 1 (davekokbwj, 2026-12-14): the asana-task marker on an OPEN issue makes
report-issue's three step-2 writes through the existing `asana-closed-message` workflow, each only where
it is not already there.

### CREATE

- [x] Template `asana-closed-message.yml` (and this repo's placed copy): `opened` added; the edit-gate judges `opened` (empty old body) and a body edit in either state; an added marker on an open issue goes to the script as `linked`.
- [x] Script `asana-closed-message.ps1`: Event `linked` -> `Invoke-LinkedWrites` (link line through html_notes, Filed placement on the repo's own board by `Select-OpenSectionMove`, the fixed `created:` comment), idempotent; superseded once the issue closes.
- [x] `Select-OpenSectionMove` and its helpers moved from `asana-open-section.ps1` into `asana-section-lib.ps1`, so both scripts share one rule.
- [x] Docs: `WORKFLOW-portable.md`, `skills/report-issue/SKILL.md`, the extension `README.md`, the script and template headers.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: 1265/1265, with ~60 new asserts (routing, link-line insertion and idempotency, created-comment form and detection, paging and a foreign next page, placement).
- [x] `closed-message-sessioncheck.tests.ps1` 110/110; `bwj-asana-move-task`, `template-selfcontained` and `move-scripts-pin` pass.
- [~] The end-to-end run of `Invoke-LinkedWrites` against Asana is not tested: `Invoke-AsanaWrite` cannot be injected without breaking the "one write site" structural asserts. Its helpers and reads are tested.

### DEPLOY: feat/5093-asana-link-on-open

An issue filed with the `asana-task` marker by a route other than `report-issue`, such as a plain
`gh issue create`, now gets the task-side link writes from the `asana-closed-message` workflow (#5093).
On `opened`, or on an edit that adds the marker to an open issue, the workflow writes the
`Tracked on GitHub:` line on top of the task, moves the card forward into Filed on the repo's own board,
and posts the fixed `created:` comment. It skips each write that is already there, so the normal
`report-issue` route writes nothing twice. A store takes it by re-placing the workflow from the
template and moving its scripts pin to this release. Until then, `closed-message-sessioncheck` reports
the copy as differing.

**Score:** 3

#### What makes this deploy extra special

A colleague whose Asana request becomes a GitHub issue hears that the work has started, whichever way
the issue was filed. Before this, the first thing they read could be that the work was finished.

**Score:** 3

#### Pull Request

asana-closed-message makes the task-side link writes for a marker on an open issue

