## fix/4941-update-plugins-moves-asana-pin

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

Issue #4941, route (a) as decided on the thread: `update-plugins` moves a bwj store's Asana scripts pin
itself and ships it through `ship-pr -HandOff`, so the pin follows the plugin release without anybody
acting (recurrence of #4829, whose #4833 only made a stale pin visible).

### CREATE

- [x] `update-plugins.ps1` (root + mirror): step 2b, `Invoke-ScriptsPinStep` and `Set-PinBranchDocument`,
      plus `-SkipScriptsPin` and three test seams.
- [x] `update-plugins` SKILL.md, the adopt-dkj-repo-workflow-bwj page and the stale-pin session-check line
      name the new route.

### TEST

- [x] `update-plugins.tests.ps1` scenarios 34-40 (moved and shipped, existing branch, off-trunk, `[LEFT]`,
      failed ship, unjudged pin, `-SkipScriptsPin` / `-DryRun`, foreign origin): 226 pass.
- [x] `closed-message-sessioncheck.tests.ps1`: 106 pass.
- [x] Victor and Sebastian's reviews handled: an origin allow-list (DKJ-Solutions, BWJ-Development), the
      configured origin read rather than the insteadOf-rewritten one, `Continue` around the one `2>&1`
      call, failure lines naming the branch left checked out, and a full issue URL in the store document.

### DEPLOY: fix/4941-update-plugins-moves-asana-pin

Running `update-plugins` in a BWJ store now also moves the store's Asana workflows to the release the
plugins run, and ships that change as a pull request that merges on green. Until now the pin had to be
moved by hand after every release, and it was missed twice, so colleagues on the Asana board read
outdated closed messages ([#4941](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4941)). It only
acts on a clean trunk, leaves a workflow that differs from its template to the maintainer, and
`-SkipScriptsPin` leaves it out.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

update-plugins moves a bwj store's Asana scripts pin and ships it

