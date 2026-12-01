## feat/4658-warn-stale-instructions-after-sync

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

#4658 (found while picking up #4654): `trunk-sync-sessionprep` fast-forwards the trunk after the harness
has already read `CLAUDE.md` and its imports, so a move that changes one leaves the session on the old
text -- in the measured consumer a dead persona import, and the orchestrator absent all session. Repair:
after a fast-forward, name the always-on files it changed and say `/clear` loads them.

### CREATE

- [x] `trunk-sync-lib.ps1`: `Invoke-TrunkFastForward` records `Before` (HEAD before the move);
  new `Get-ChangedInstructionFile` diffs `Before..HEAD` against the root `CLAUDE.md`, the files it
  `@`-imports inside the repo (followed through imports, five levels), and unscoped `.claude/rules/*.md`
  (a rule with `paths:` is not always-on). Mirror regenerated.
- [x] `trunk-sync-sessionprep.ps1`: after `synced`, one `[WARN]` line naming up to five changed files
  and `/clear`.

### TEST

- [x] `trunk-sync.tests.ps1`: 61 pass. New cases: an ordinary move says nothing; a scoped rule and an
  ordinary file say nothing; a nested import and an unscoped rule are named with the cure; no
  before-commit claims nothing. The full gate runs in `ship-pr`.

### DEPLOY: feat/4658-warn-stale-instructions-after-sync

When `trunk-sync-sessionprep` fast-forwards the trunk at session start and the move changed an always-on
instruction file -- the root `CLAUDE.md`, a file it imports inside the repo, or an unscoped
`.claude/rules/*.md` -- it now adds a `[WARN]` line naming them and saying `/clear` loads the new text.
Until now such a session silently ran on the instructions from before the sync, a dead import included
(`Get-ChangedInstructionFile` in `trunk-sync-lib.ps1`, #4658).

**Score:** 2

#### What makes this deploy extra special

A session that starts on a trunk the sync just moved is told when its rules are out of date, instead of
quietly working without a persona or rule that the update brought in.

**Score:** 3

#### Pull Request

trunk-sync-sessionprep warns when a fast-forward changed instructions the session already read
