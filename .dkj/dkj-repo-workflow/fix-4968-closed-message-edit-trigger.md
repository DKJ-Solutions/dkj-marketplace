## fix/4968-closed-message-edit-trigger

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

#4968: the job's `if:` let an edit through on the substring `asana-task:`, so a prose mention or an
empty marker in the old body blocked a later real marker for good, silently. GitHub expressions have
no regex, so the edit is now judged in a job of its own by `Resolve-AsanaTaskRef`, the parser the
script already uses. No new script file: consumers' placed copies pin a released ref, and only
functions that exist there (`asana-task-lib.ps1`, v8.10.0) may be called.

### CREATE

- [x] Template `asana-closed-message.yml`: a new `edit-gate` job (no secret, no concurrency group,
      libs only at the same pin) resolves the old and new body, which it reads from env, and outputs
      `adds-task=true` only when a GID newly resolves. `closed-message` `needs` it, behind `!cancelled()`.
- [x] This repo's placed copy `.github/workflows/asana-closed-message.yml`: the same change, with both
      `ref:` lines on v8.10.0. The pin scripts already replace every `ref:` line.
- [x] `dkj-repo-workflow-bwj.tests.ps1`: shape asserts for the gate and the `needs`, the old substring
      test asserted gone, and decision cases (prose mention, empty marker, same marker, prose-only new body).

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1` 1167/0, `closed-message-sessioncheck.tests.ps1` 106/0,
      `move-scripts-pin.tests.ps1` 22/0. The full gate is `ship-pr`'s.

### DEPLOY: fix/4968-closed-message-edit-trigger

The Asana closed message now goes out when an Asana task is linked to an already closed issue, even
where the issue's text mentioned `asana-task:` before, or an earlier edit added an empty marker. Until
now either case left the message silent with no signal
([#4968](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4968)). The edit is judged by
the same marker parser the script uses, in a job that holds no secret.

**Score:** 2

#### What makes this deploy extra special

In a store repo that takes the new template, a requester whose task was linked to a closed issue
after the fact now hears that it closed, instead of hearing nothing.

**Score:** 2

#### Pull Request

asana-closed-message: an edit passes only when a real Asana marker newly resolves

