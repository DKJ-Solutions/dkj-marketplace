## feat/4609-prepare-release-notes-url-summary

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

Inbound #4609 (one part of #4610, its item 5): `prepare-release` printed the audience notes link only under
runbook step 9, so the preparation close-out, built from the `== summary ==` block, went out without it.
`publish-page -CheckAuth` prints the `url :` line before it checks the login, so the link is already parsed
even when that check refuses. Only the summary has to print it. The optional `live-preflight` and
`notify-live` part is left to #4610, which maps the whole release-day route.

### CREATE

- [x] `prepare-release.ps1`: the summary leads with a `NOTES URL` line wherever `Get-BwjPagesConfig` is
  answered, whatever else the run reports. Where the login check refused, it still prints, with that failure beside it.
- [x] `skills/prepare-release/SKILL.md`: names the line, and says the preparation close-out relays it.
- [x] `dkj-repo-workflow-bwj.tests.ps1`: two static asserts, one that the line leads the summary and one that a refusal marks it.

### TEST

- [x] The script parses clean, and both new assert regexes match the edited driver (checked in isolation). The full suite is `ship-pr`'s gate.

### DEPLOY: feat/4609-prepare-release-notes-url-summary

`prepare-release`'s `== summary ==` now leads with a `NOTES URL` line, the audience release-notes page's
shareable link, whatever else the run reports, and the skill page has the preparation close-out relay it
([`prepare-release`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/skills/prepare-release/SKILL.md), #4609).

**Score:** 2

#### What makes this deploy extra special

A BWJ store owner preparing a release gets the shareable release-notes link in the preparation close-out,
even when the publish login is still missing. Until now it appeared only inside runbook step 9, and the
close-out went out without it.

**Score:** 3

#### Pull Request

prepare-release: print the audience release-notes URL in the summary

