## fix/4617-checks-read-job-token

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

#4617: a fine-grained PAT is offered no Checks permission (GitHub Apps only, and GitHub's own token docs
list the Checks API as a fine-grained-token gap), so #4447's four documented scopes cannot be set and
ship-pr under FOLD_PUSH_TOKEN cannot read check runs in a private repo. The issue's second option is
taken: the check reads go out under the job token.

### CREATE

- [x] `ship-pr.ps1`: `Invoke-ChecksRead` runs every Checks-API read (the six `gh pr checks` calls and the
  annotations read) as `SHIP_CHECKS_TOKEN` when set, restoring `GH_TOKEN` in `finally`
- [x] Runner template (`ci-floor-runners-lib.ps1`) and this repo's own `merge-on-green.yml`: the Ship it
  step sets `SHIP_CHECKS_TOKEN: ${{ secrets.GITHUB_TOKEN }}`; the header names two PAT read scopes
- [x] `adopt-ci-floor.ps1`: printout corrected, and a `[checks-token]` advisory for a runner placed before this
- [x] `adopt-dkj-repo-workflow` skill: the scope paragraph corrected, with the one-line repair for old runners

### TEST

- [x] `ship-pr-trusted-root.tests.ps1` Part 4: the extracted function swaps and restores the token, and no
  check read in ship-pr bypasses it
- [x] `adopt-ci-floor.tests.ps1`: scope wording, the Ship it step's two tokens, and the advisory
- [x] Full lint + test gate through open-pr

### DEPLOY: fix/4617-checks-read-job-token

The merge-on-green sweep now reads a pull request's checks with the workflow's own job token, so a
fine-grained PAT stored as `FOLD_PUSH_TOKEN` only has to write, plus read Actions and Issues. #4447 had
asked for a Checks scope on that PAT, which GitHub does not offer on a fine-grained token at all.

**Score:** 3

#### What makes this deploy extra special

In a private repository the sweep could not merge a green pull request with any fine-grained PAT,
because no settable scope let it read check runs. A runner adopted from this release on reads them with
the job token. An existing runner needs one line, `SHIP_CHECKS_TOKEN: ${{ secrets.GITHUB_TOKEN }}`, under
its Ship it step's `env:`, and re-running `adopt-ci-floor` names a runner that lacks it.

**Score:** 4

#### Pull Request

merge-on-green reads checks with the job token, since a fine-grained PAT has no Checks permission
