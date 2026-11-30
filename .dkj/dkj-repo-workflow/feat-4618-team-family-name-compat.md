## feat/4618-team-family-name-compat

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

Step 1 of #4618 (part of it, does not close it): compatibility before the `dkj-subagents` ->
`dkj-specialists` rename. Every script that recognises the team family by name, or reads the seam under
`.dkj/`, accepts both names. Nothing is renamed, and every writer still writes `dkj-subagents`. Steps 2-5
stay on the issue.

### CREATE

- [x] `check-report-lib.ps1`: `Get-TeamFamilyNames` (Current + Accepted, new first), `Test-IsTeamPluginName`, `Get-TeamPluginShortName`; `Get-SeamPaths` probes `.dkj/dkj-specialists`, then `.dkj/dkj-subagents`, then `.claude/specialists`; `Resolve-SeamRosterPath` knows every `.dkj/` name
- [x] plugin-kind lint holds each prefix to its own umbrella folder
- [x] `companion-plugin-sessioncheck`: one row per family name
- [x] `roster-sessioncheck` move notice, `teardown.ps1` fallback probe and import recognition
- [x] `always-on-budget-lib` reads a baseline under the new name first
- [x] Admin: `Get-AdminLensDir` (general-pages-lib), used by the lens pages, the specialist page and the consumer dashboard; a lens page names the folder it sits in
- [x] plugin mirrors rebuilt (`build-shared-scripts.ps1`)

### TEST

- [x] `check-report-lib` 424/0 (family helpers, the seam under either name, roster-path mapping, fresh repo still scaffolded under the current name)
- [x] `always-on-budget` 137/0, `dev-pages` 836/0, `companion-plugin-sessioncheck` 16/0, `teardown` 249/0, `consumer-dashboard` 258/0, `check-plugin-integrity-roster` green
- [x] Victor's review applied

### DEPLOY: feat/4618-team-family-name-compat

The scripts now accept the specialist team family under both its current name `dkj-subagents` and its
coming name `dkj-specialists`: plugin names, the umbrella folder and the `.dkj/` seam folder, new name
first. Nothing is renamed and nothing new is written. This is step 1 of #4618, so the coming rename does
not break a consumer that updates before it migrates.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Accept dkj-specialists beside dkj-subagents for the team family and seam (#4618 step 1)

