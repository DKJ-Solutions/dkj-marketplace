## fix/4853-cut-certificate-waits-on-running-run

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

#4853's reason verified: `Read-MainPushCertificate` never passed `-AllChecksJson`, so the #3344 rule
(an absent check reads as in flight while siblings are pending) could not fire on the cut's path, and the
grace reads (~2 min) ran out before `lint-en-tests` registered.

### CREATE

- [x] `cut-release.ps1`: the main-push reader returns the commit's check list as `AllChecksJson` too, and both certificate calls pass it on
- [x] `gate-lib.ps1`: the not-registered refusal is worded by cause, and no longer says "not among this trunk's required checks"
- [x] Plugin mirrors of both scripts kept byte-identical

### TEST

- [x] `gate-lib.tests.ps1`: wording asserts plus source asserts on the reader; suite green standalone (335 pass, 0 fail)

### DEPLOY: fix/4853-cut-certificate-waits-on-running-run

A cut on a freshly merged trunk now waits for the main-push run while its shards are still running
(within the first round's five-minute bound) instead of giving up after about two minutes and running the
full local gates. At v8.7.0 that would have saved about seven minutes of local gates.

**Score:** 3

#### What makes this deploy extra special

A consumer cutting a release right after a merge now has its gates stood down by CI's green, where it
used to re-run them locally. When the certificate is refused, the refusal now names the cause, timing or a
run that finished without the check, instead of pointing at the ruleset.

**Score:** 2

#### Pull Request

cut-release: the CI certificate waits while the main-push run is still running, instead of giving up before its summary check registers

