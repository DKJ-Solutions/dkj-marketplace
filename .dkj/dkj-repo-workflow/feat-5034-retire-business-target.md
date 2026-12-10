## feat/5034-retire-business-target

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

Issue #5034: at the v8.12.0 cut the owner declined Block 3, because nobody receives the plugins through
`BWJ-ecommerce/claude-plugins-bwj` any more. The decision the issue leaves to this branch: the script,
`Get-BusinessMarketplacePlugins` and their suites **stay as a dormant capability** (`-TargetRepo` still
publishes the same subset to a named target); only this repo's default target goes.

### CREATE

- [x] `scripts/repo-config.ps1`: `$script:BusinessMarketplaceRepo = ''` with a dated RETIRED paragraph;
      the #4211 reasoning in the plugin-list block says that publication has no reader here any more.
- [x] `scripts/tests/repo-config.tests.ps1`: the owner/name assert becomes a pin on `''`.
- [x] `plugins/ADOPTION.md`: the Claude App package paragraph says the source repo's own target is retired.

### TEST

- [x] `repo-config.tests.ps1` and `publish-to-business.tests.ps1` run in `ship-pr`'s gate; the latter
      builds its own seam, so it is untouched by the empty default.

### DEPLOY: feat/5034-retire-business-target

**The business marketplace publication target is retired** (#5034). `Get-BusinessMarketplaceRepo` in
`scripts/repo-config.ps1` now answers `''`, so a cut in this repo no longer offers the `cut-release`
skill's Block 3. Nobody received the plugins through `BWJ-ecommerce/claude-plugins-bwj` any more, and the
session account could not read it. `publish-to-business.ps1`, `Get-BusinessMarketplacePlugins` and their
suites stay as a dormant capability for a target named with `-TargetRepo`; `repo-config.tests.ps1` pins
the empty default so a target does not return by a stray edit.

**Score:** 1

#### What makes this deploy extra special

N/A: this repo's own release step only; consumers have no such target.

**Score:** N/A

#### Pull Request

Retire the business marketplace publication target
