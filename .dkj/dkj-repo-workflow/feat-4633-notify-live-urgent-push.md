## feat/4633-notify-live-urgent-push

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

Inbound #4633 verified: `notify-live.ps1` read only a tag range, so an urgent push had no route, and
`Get-LiveMessageVerdict` already gives the right answer for a named issue. So the route is an alternative
to steps 1-2 only; the verdict and the marker are reused unchanged.

### CREATE

- [x] `live-message-rules.ps1`: `-LiveSince` beside `-Version` on the message lines, the html and the issue comment (`Get-LiveMessageTail`, `ConvertTo-LiveSinceDate`)
- [x] `notify-live.ps1`: `-Issue` + `-LiveSince` replace steps 1-2; range parameters, a bad number, a bad or future day refused
- [x] `skills/notify-live/SKILL.md` and the script's help document the route

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: message form, refusals, marker suppresses the next cut's run -- 1117 asserts green
- [x] Manual dry run against two real closed issues: named, judged, nothing written
- [x] Review: Victor (GID check hoisted, a PR number skipped by name), Sebastian (no blocking findings), Edith (the -LiveSince block wording disambiguated)

### DEPLOY: feat/4633-notify-live-urgent-push

`notify-live` gains a route for an urgent push outside the release: `-Issue <n>[,<n>] -LiveSince
<yyyy-MM-dd>` names the issues that push put live instead of a release range, and tells each owed task
*"is now **live** (since <day>), ahead of the planned release."* The verdict and the marker are the
range run's own, so the next cut's run skips a task already told rather than telling it again a week
late under the wrong version.

**Score:** 3

#### What makes this deploy extra special

A store that pushes urgently outside its release can now tell the Asana requester the day it went live,
with one command, instead of a hand-written comment the next cut would contradict.

**Score:** 3

#### Pull Request

notify-live tells a task its issue went live in an urgent push outside the release

