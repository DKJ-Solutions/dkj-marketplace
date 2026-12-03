## feat/4792-measure-prs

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

A stopwatch for pull requests (#4792): time each merged PR from GitHub data and split its open-to-merge time into phases, so the merge path can be made faster where it actually loses time. The Admin page with a bar per PR is a second branch, because it is a visible result that waits for the owner's look.

#### Choices made

- **GitHub data, not the session's transcripts.** The Stopwatch already splits a `ship-pr` call inside a session; what it cannot see is a PR the merge-on-green sweep finishes later, and that is where the wait was (#4791). Reading the PR, its commits and the CI runs on each head needs only `gh`, so it also works in a private repo.
- **Every minute goes to exactly one phase.** The timeline is walked in order and the CI rounds are clamped so they never overlap; the scratch prototype double-counted and measured the first round from the commit date.
- **Shipped in `dkj-repo-workflow`, with `disable-model-invocation: true`.** It is for private consumers too, and a page run by name costs no session any always-on tokens.

### CREATE

- [x] `scripts/lib/measure-prs-lib.ps1`: `Test-PrTrunkMergeMessage`, `Get-PrStopwatchTimeline`, `Get-PrStopwatchTotals`
- [x] `scripts/maintenance/measure-prs.ps1`: reads `gh pr list`, the commits and the CI runs per head; a table per PR and a total per phase, or `-Json`
- [x] Registered in `Get-SharedScriptPairs` (script and lib), mirrored into the plugin, listed in its scripts README, with the `measure-prs` skill page

### TEST

- [x] `scripts/tests/measure-prs.tests.ps1`, 35 asserts on the timestamps of real merged PRs (a live ship, a swept PR, two overlapping laps, a trunk merge that is no lap, the edges), registered in `suite-groups.json`
- [x] Run against this repo: the last 20 merged PRs in 28 s, phases summing to each total -- CI 21%, forward laps 10%, waiting in line 35%, green to merge 34%
- [x] `check-plugin-integrity` and `check-script-contract`: 0 errors
- [x] Review (code, security, copy) applied: two `gh` calls per PR instead of one per commit, a trunk merge counts as a lap only after a green round, ISO dates in `-Json` on both PowerShells, `-Repo` held to `owner/name`, control characters stripped from titles, an empty list handled, the trust note on dot-sourcing `repo-config.ps1`

### DEPLOY: feat/4792-measure-prs

A new skill, `measure-prs`, times each recently merged pull request from GitHub data and splits its
open-to-merge time into CI, forward laps, waiting in line and green-to-merge, with a total per phase. It
needs only `gh`, writes nothing, and works in a private repo as well.

**Score:** 3

#### What makes this deploy extra special

A maintainer who finds merging slow can now see where the minutes go, per pull request, instead of
guessing. On this repo it showed that two thirds of a PR's time was waiting, not testing.

**Score:** 2

#### Pull Request

A stopwatch for pull requests: measure-prs times each merged PR from GitHub data
