## fix/4944-target-mirror-label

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

#4944: a `bwj` issue filed on dkj-marketplace from a store session got no Asana card. Verified: both
reach-label guards resolve the label from the SESSION's repo (`Get-ProjectMirrorLabel` on
`CLAUDE_PROJECT_DIR`), so a store session (`minor`) never matched a `--label bwj` call at all. Route
taken, of the two the issue named: the guards resolve the TARGET repo's label, from a by-name table in
the lib (no new hook).

### CREATE

- [x] `asana-mirror-gate.ps1`: `$script:AsanaMirrorFixedLabels` (`dkj-marketplace` and its retired name to
  `bwj`) and `Get-RepoMirrorLabel -Repo -SessionLabel`.
- [x] `guard-reach-reason.ps1`: calls collected under the session label plus the table's labels, each
  judged only under its own repo's label; messages grouped per label; the refusal names report-issue
  steps 2-3 for the card.
- [x] `guard-asana-mirror.ps1`: each ref judged against its own repo's label, named beside the ref.

### TEST

- [x] `guard-reach-reason.tests.ps1`: 67 passed, 0 failed. It covers a `bwj` create on dkj-marketplace
  from a `minor` session, which is refused without `## Why bwj` and passes with it. `## Why minor` does
  not satisfy it, `--label bwj` on a store is not judged, and a store `minor` call is still refused.
- [x] `guard-asana-mirror.tests.ps1`: 86 passed, 0 failed, including an assert that the lib table agrees
  with this repo's own `Get-AsanaMirrorLabel`.
- [x] `check-plugin-integrity.ps1`: 0 errors.

### DEPLOY: fix/4944-target-mirror-label

A BWJ store session that filed a `bwj` issue here with a plain `gh issue create` was never stopped, so
the issue reached the tracker with no `## Why bwj` section and BWJ's Asana board got no card (#4941). The
two reach-label guards now judge each call against its target repo's label, so that call is refused until
the section is written, and the refusal points at report-issue's card steps.

**Score:** 2

#### What makes this deploy extra special

A store session that files a `bwj` issue on dkj-marketplace is now held to the `## Why bwj` section and
told to make the Asana card. Until now nothing stopped that filing, so the colleague following the label
never got a card.

**Score:** 2

#### Pull Request

Reach-label guards judge the target repo's mirror label, not the session's

