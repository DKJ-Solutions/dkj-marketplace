## feat/4955-endpoint-folder-check

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

Make `vault-check` hold #4953's endpoint-folder rule (#4955). An endpoint is detected as a folder under the
flat root with no subfolder (a *None* question has no answers), so no wording of *None* has to be parsed.
The open point of the issue is settled as the hub setting `endpoint snippet`, passed as `-EndpointSnippet`.

### CREATE

- [x] `check-links.ps1`: `-FlatRoot` reports `endpoint-view:`; `-EndpointSnippet` adds
  `endpoint-snippet-missing:` and `endpoint-snippet-stale:`; three new refusals.
- [x] `vault-check/SKILL.md`: parameters, findings, refusals and description.
- [x] Ian's manual: the snippet is named in the hub's settings as `endpoint snippet`, and `vault-check`
  checks the rule.

### TEST

- [x] `scripts/tests/vault-check.tests.ps1`: a flat hub with a good endpoint, a wrong view name, a dead
  `.base`, a missing folder note and a view in a code fence; snippet missing, stale and case mismatch;
  a case variant beside the right path, a commented-out line, two leaf flat roots; the three refusals;
  nothing written. 31 passed, 0 failed.

### DEPLOY: feat/4955-endpoint-folder-check

In a life hub with the flat, question-driven shape, `vault-check` now also reports an endpoint folder
whose folder note shows no view of the shared `.base`, and, given the hub's `endpoint snippet`, an
endpoint missing from the CSS snippet that collapses it in the file explorer, or a snippet line that is
no endpoint any more ([#4955](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4955)). A
forgotten line no longer shows up only as an expanded folder of hundreds of notes.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** 1

#### Pull Request

vault-check reports an endpoint folder without its view or its collapse-snippet line

