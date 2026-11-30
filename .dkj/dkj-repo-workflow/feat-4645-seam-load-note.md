## feat/4645-seam-load-note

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

#4645: the seam-mode load note `bootstrap.ps1` writes into Chris's lens named the seam inclusion as a
literal. The script already resolves the seam (`$seam.RelInclusion`), so the note takes it from there,
falling back to the current literal where no seam resolves.

### CREATE

- [x] `bootstrap.ps1`: build the seam-mode `$loadNote` from `$script:seam.RelInclusion`, with the old
  literal as the fallback when `$seam` is null.
- [x] `bootstrap-drift.tests.ps1`: new block 1a' pins the note for a fresh consumer
  (`.dkj/dkj-specialists/SPECIALISTS.md`) and for a consumer whose seam still carries the former family
  name (`.dkj/dkj-subagents/SPECIALISTS.md`, and no literal `.dkj/dkj-specialists/` path in it).

### TEST

- [x] `bootstrap-drift.tests.ps1` run on its own while writing the new block: 247 asserts passed,
  the five new ones among them. The former-family asserts fail against the old literal.

### DEPLOY: feat/4645-seam-load-note

`specialists-init`'s `bootstrap.ps1` now names the seam in Chris's lens load note through the resolved
seam, not a literal ([#4645](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4645)). It prevents
a failure that has not happened yet: the literal went stale in six consumers when the seam moved
(#4618), and a consumer still on `.dkj/dkj-subagents/` got a note naming a file it does not have.
`bootstrap-drift.tests.ps1` pins both seam names.

**Score:** 1

A consumer bootstrapped on a former-family seam reads a load note that names its real `SPECIALISTS.md`;
nobody notices unless they read that line.

**Score:** 1

#### What makes this deploy extra special

Nothing beyond the fix itself.

**Score:** N/A

#### Pull Request

specialists-init bootstrap: name the seam path in Chris's lens load note through $seam

