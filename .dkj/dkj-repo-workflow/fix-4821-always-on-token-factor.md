## fix/4821-always-on-token-factor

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

Issue #4821: the token factor 3.12 was calibrated on prose skill pages, and every caller prices the
link-dense always-on documents, which count_tokens put at 2.75 bytes/token (~12% under-stated). The
claim "no API prices documents" is false. Repair: recalibrate on the subject, correct the claim. The
optional `-Exact` count_tokens switch the issue floated is left out: it adds an outbound API call and a
credential to a measurement script, for a figure the recalibrated estimate now gets within ~10%.

### CREATE

- [x] `Get-CalibratedCharsPerToken` recalibrated to 2.75 (n=8 always-on documents, December 4, 2026), 3.12 kept as history with the corpus lesson
- [x] The false "no API prices documents" sentence corrected wherever it stood (lib, measure-always-on, script-contract record and the blueprint generated from it, repo-config comment, measure-skill page, performance lens)
- [x] Dashboard and session-start template fallbacks follow the factor; mirrors regenerated
- [x] Performance manual gains "calibrate on the corpus you will price"; the lens records the recalibration

### TEST

- [x] `measure-always-on.tests.ps1` repinned (2.75, 364, 3636): 119 passed, 0 failed
- [x] `measure-session-start`, `dev-pages`, `shared-scripts` suites pass (they pass their factor explicitly)

### DEPLOY: fix/4821-always-on-token-factor

Every always-on token estimate (`measure-always-on`, the `always-on-sessioncheck` line, the budget
check's token figure, the dashboards) now uses 2.75 bytes/token, calibrated on the always-on documents
themselves, so it reads ~12% higher and close to what count_tokens reports. The byte budget itself is
unchanged.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

measure-context-lib: recalibrate the token factor on the always-on documents it prices

