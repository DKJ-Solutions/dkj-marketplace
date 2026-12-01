## feat/4657-stop-leftover-admin-processes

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

Inbound #4657, the owner's decision: an `orphan` or `stale` verdict is proof enough to STOP admin servers
and dev-preview watchers (only those; branches, worktrees, stashes and fixtures keep the merge-proof rule
of September 10, 2026). Measured on a consumer: three leftovers, about 200 MB, piled up because nobody ran
the printed `Stop-Process` lines.

#### Review residue, accepted

- A register caught mid-rewrite during a plugin update could call the current admin stale; the cost is
  one admin restart on demand (security review A2).
- A millisecond window remains between the identity re-read and `taskkill`, which is not bound to a
  creation time (A3).

### CREATE

- [x] `check-admin-processes.ps1 -Stop`: stops each orphan/stale finding as a tree (`taskkill /T /F`),
  re-reads the pid's creation time first (a reused pid is never touched), refuses its own pid and its
  ancestors, verifies under one shared 4 s wait budget, and reports one `[OK] stopped N ... about X MB`
  line plus a `[WARN] ... would not stop` per survivor. Fixture seam `-SurvivingPidsForTest`.
- [x] `Get-AdminProcessVerdict`: the script must sit in `apps\admin\pages\`, and a `-Command` /
  `-EncodedCommand` (or `-c`, `-ec`, `-e`, `-enc`) in the option run means the `-File` is only text --
  both measured as misclassified before.
- [x] The `admin-processes-sessioncheck` hook passes `-Stop`; tidy-machine lane 13 does too, except under
  `-DryRun`. Skill page updated, mirrors regenerated.

### TEST

- [x] New `check-admin-processes.tests.ps1` (18 pass) and `tidy-lib.tests.ps1` (144 pass, four new
  lookalike asserts). The real check run on this machine still reads 8 live processes as live.
- [x] Code review and security review on the diff; their findings are folded in above or accepted in
  PLAN. The real `taskkill` path is not exercised by a suite: it cannot run safely there.

### DEPLOY: feat/4657-stop-leftover-admin-processes

The `admin-processes-sessioncheck` hook now stops admin servers and dev-preview watchers that outlived
the run that started them (verdict `orphan` or `stale`), instead of only listing them with a
`Stop-Process` line: one `[OK] stopped N leftover admin process(es), about X MB.` line, and a `[WARN]`
only for one that would not stop. `check-admin-processes.ps1` gains `-Stop`, tidy-machine lane 13 uses
it outside `-DryRun`, and a stop re-checks the pid's identity first and never touches the checking run's
own tree. The admin-process verdict also no longer mistakes a same-named script outside
`apps\admin\pages\`, or a `-Command` that merely names the script, for an admin process (#4657).

**Score:** 2

#### What makes this deploy extra special

Leftover admin processes from older plugin versions or ended runs no longer pile up in memory unseen:
the next session start clears them and says how much it freed.

**Score:** 3

#### Pull Request

admin-processes-sessioncheck stops stale and orphan admin processes instead of only reporting them
