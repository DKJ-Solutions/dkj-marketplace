## feat/4562-gate-small-change-lane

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

open-pr checks a PR body's 'Lane: small-change' line against the diff's size and excluded paths

### CREATE

- [x] `pr-body-lib.ps1`: `Test-SmallChangeLaneClaim`, `Get-SmallChangeExcludedReason`, `Get-SmallChangeLaneFindings`, pure functions of the body and the diff
- [x] `open-pr.ps1`: the lane gate, before the label gate and the suites, reading `-Body` or the open PR's body
- [x] plugin mirrors synced; Chris's manual names the gate in its lane paragraph

### TEST

- [x] `pr-body.tests.ps1`: claim detection, the exclusion list, and the line, file, new-file and excluded-path findings (291 asserts green, review findings included)
- [x] smoke run of the gate's git half against this branch: the branch document is not counted

### DEPLOY: feat/4562-gate-small-change-lane

`open-pr` now holds a PR body's `Lane: small-change` line against the diff before the gates run. More
than thirty changed lines, more than three files, a new file, or a path on the lane's exclusion list
(agent defs, personas, manuals, skills, hooks, scripts, any `CLAUDE.md`, plugin content, everything under
`.claude/` and `.github/`, manifests and dependency files, tooling configuration, `.gitignore`,
`CODEOWNERS`, environment files) refuses the PR, and the way past is to drop the line and take the full
chain. The branch document is not counted, and a non-ASCII path is unquoted before it is matched. The
security-relevant exclusion, and the structural ones a path cannot show (schema, locale keys), stay the
reader's judgement
([#4562](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4562)).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Gate the small-change lane against the diff

Plugins: dkj-repo-workflow, dkj-subagents-alpha

