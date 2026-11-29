## fix/4578-guard-backtick-escape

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

Resolves #4578: the trunk-commit rule read any backtick in an `-m` value as a command substitution, so
`git commit -m "release: v7.9.0 release notes`n`nCo-Authored-By: ..."` was refused although its subject is
a literal `release:`.

### CREATE

- [x] `Get-TrunkCommitViolation` in `scripts/lib/working-copy-guard-lib.ps1` (and its byte-identical plugin
  mirror): a value that holds a backtick is judged on its literal text up to the first backtick or `$`; that
  text passes when it starts with an allowed prefix. A leading `$` stays refused, and the refusal now names
  the two-`-m` form for a trailer.

### TEST

- [x] Six asserts in `scripts/tests/working-copy-guard-lib.tests.ps1`: the measured release-notes commit and
  a `fold:` one pass; a `fix:` subject with a trailer, an escaped dollar first, a backtick inside the prefix
  and a bash backtick substitution stay refused. Suite: 227 passed, 0 failed.

### DEPLOY: fix/4578-guard-backtick-escape

The trunk guard now lets a `release:` or `fold:` commit through when its `-m` adds a trailer with
PowerShell's backtick-n escape (#4578). It judges the literal text before the first backtick or `$`, and a
refused message now names the two-`-m` form.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

guard-working-copy reads a backtick escape in -m as literal

