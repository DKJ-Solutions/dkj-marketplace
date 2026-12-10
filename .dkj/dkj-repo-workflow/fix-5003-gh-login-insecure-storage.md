## fix/5003-gh-login-insecure-storage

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

Issue #5003: option 1 of `check-git-identity.ps1`'s fix advice (#4961) prescribed a plain
`gh auth login` under a per-folder `GH_CONFIG_DIR`. On Windows that login writes the token to the OS
keyring, whose active-account key every gh config folder shares, so it switched the whole machine.
The measured working form is `gh auth login --insecure-storage`, which keeps the token in the folder's
own `hosts.yml`. The issue's second idea (flag a per-folder config already on keyring storage) is a
"could": left out, because the advice is the repair and a stored-config probe is a check of its own.

### CREATE

- [x] `scripts/lint/check-git-identity.ps1` and its plugin mirror: option 1 prints
  `gh auth login --insecure-storage` and three lines on why (the shared keyring key).
- [x] `scripts/tests/git-identity-gate.tests.ps1`: an assert holds the flag and the keyring reason in
  the report.

### TEST

- [x] The suite and the gates run in `ship-pr`'s gate.

### DEPLOY: fix/5003-gh-login-insecure-storage

`git-identity-sessioncheck`'s first way out of a gh/git account mismatch now says
`gh auth login --insecure-storage` under the per-folder `GH_CONFIG_DIR`, and why: a plain login put
the token in the OS keyring, whose active-account key every gh config folder shares, so following the
advice switched the whole machine to the other account (#5003), the failure #4961 set out to avoid.

**Score:** 2

#### What makes this deploy extra special

A maintainer who works in two GitHub accounts on one machine and follows the session check's advice
no longer logs every other session on that machine into the wrong account.

**Score:** 3

#### Pull Request

git-identity-sessioncheck option 1: log in with --insecure-storage

