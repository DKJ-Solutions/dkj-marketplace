## fix/4979-closed-message-source-templates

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

#4979: in the source repo, `closed-message-sessioncheck` compared the repo's workflows against the
installed release's templates, so a template fix merged since the last cut read as drift on every
session start, and the remedy it named would have reverted the fix. Verified at line 386 of the hook.

### CREATE

- [x] The hook prefers the tree's own `templates/` folder where the checkout holds one (the source repo); `-TemplateRootOverride` still wins, and a consumer still reads `${CLAUDE_PLUGIN_ROOT}/templates`.
- [x] Two cases in `closed-message-sessioncheck.tests.ps1`: the measured case is silent, and a checkout without the tree's templates still reports the drift against the installed copy.

### TEST

- [x] `closed-message-sessioncheck.tests.ps1` standalone: 108 passed, 0 failed.

### DEPLOY: fix/4979-closed-message-source-templates

In this repo, `closed-message-sessioncheck` now compares the workflows against the tree's own templates
instead of the installed release's, so a template fix merged since the last cut no longer raises an
`[ERROR]` on every session start whose remedy would revert it (#4979). It reaches sessions here from
the next release on.

**Score:** 2

#### What makes this deploy extra special

N/A -- a consumer holds no plugin tree, so it reads the installed templates exactly as before.

**Score:** N/A

#### Pull Request

closed-message-sessioncheck: compare against the tree's templates in the source repo

