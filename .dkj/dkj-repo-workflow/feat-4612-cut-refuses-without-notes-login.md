## feat/4612-cut-refuses-without-notes-login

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

#4612: turn the advisory release-notes login check into a refusing gate. The gate goes in `cut-release`, the
one release-day step this tree owns that comes before the cut's own irreversible acts (commit, tag, push).
The live push runs through `live-preflight` in the Shopify team plugin, outside this tree. Built after
#4624, which added the BWJ notes route this gate sits on.

### CREATE

- [x] `cut-release.ps1` (root + mirror): where the cut drafts a note, the worker seam is unanswered and `Get-BwjPagesConfig` is, the cut resolves `dkj-repo-workflow-bwj`'s `publish-page.ps1` through `Resolve-PluginScript`. Before the lint and test gates it runs `-ShowUrl` (no notes token: a warning, and the gate steps aside), then `-CheckAuth` (refused: exit 1 with both fixes, `! npx wrangler login` typed out). It has no bypass switch.
- [x] `prepare-release.ps1`: a refused login with a token present is a `BLOCKER` (its own summary line plus ATTENTION detail) saying the cut will refuse. A missing token keeps a plain ATTENTION, because the cut only warns there.
- [x] Docs: the `cut-release`, `prepare-release` and `publish-page` skill pages, plus `publish-page.ps1`'s `-CheckAuth` help.

### TEST

- [x] `cut-release-guardrail.tests.ps1`: the gate sits before the lint/test block, has its condition, probes `-ShowUrl` and then `-CheckAuth`, refuses with exit 1, and names `npx wrangler login` and `CLOUDFLARE_API_TOKEN` (139 asserts green).
- [x] `dkj-repo-workflow-bwj.tests.ps1`: the BLOCKER line, gated on the token being present (1100 asserts green). `build-shared-scripts -Check` is in sync.

### DEPLOY: feat/4612-cut-refuses-without-notes-login

Before this, a BWJ store's cut could tag a release whose release-notes page could not be published from this
machine: the login check only advised, days ahead. Now a cut that owes the notes page refuses before its gates
until a publish route is proven (`CLOUDFLARE_API_TOKEN`, or `! npx wrangler login`, which only a person can
type). `prepare-release` names a refused login as a BLOCKER for the day (#4612).

**Score:** 2

#### What makes this deploy extra special

For a BWJ store maintainer: a release cut now stops at its start, rather than after the tag, when this machine has no Cloudflare login for the release-notes page, and it says the one line to type.

**Score:** 3

#### Pull Request

BWJ store cut refuses to start until the release-notes publish login is proven

