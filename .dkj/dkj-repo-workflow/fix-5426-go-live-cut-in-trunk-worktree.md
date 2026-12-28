## fix/5426-go-live-cut-in-trunk-worktree

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

Inbound #5426, measured in a store consumer at v3.7.0: a second session moved the checkout to a feature
branch while go-live ran, and step 7 (`cut-release`, which refuses off the trunk) left the release live
and uncut. Verified in the tree: go-live never reads `HEAD`, and steps 7-9 run in `$repoRoot` whatever
branch it holds. The issue's option 1 (a temporary worktree on the trunk) is taken, with one bound: git
refuses one branch in two worktrees, so a checkout that IS on the trunk runs the steps in place.

### CREATE

- [x] `Get-GoLiveCutPlace` in `go-live-rules.ps1`: `here` on the trunk (case-sensitive), `worktree` on any other branch or a detached HEAD.
- [x] `go-live.ps1`: before step 7, read the branch; in `worktree` mode add a temporary worktree on the trunk, run steps 7-9 there, and remove it in a `finally`. A failed `worktree add` stops with the `-ResumeFrom cut` line and the worktree route. `$script:PluginPayloadRepoRoot` stays on the real checkout, where the plugin registration is keyed.
- [x] The step list in `.DESCRIPTION` and the go-live `SKILL.md` name the rule.

### TEST

- [x] `scripts/tests/bwj-go-live.tests.ps1` run alone: 106 pass, 0 fail, with new asserts for on-trunk, another branch, empty/whitespace/null HEAD and a case-differing name.
- [x] `go-live.ps1` parses; the three edited `.ps1` files are pure ASCII; `exit` inside `try` still runs the `finally`, so a refusal at steps 7-9 removes the worktree.
- [~] The worktree path end to end: go-live reaches gh and a real store and is not driven (its `.NOTES`); the consumer's own recovery on the measured day was this same `git worktree add <dir> main` route.

### DEPLOY: fix/5426-go-live-cut-in-trunk-worktree

`go-live` now runs the cut, notify and sweep steps on the trunk even when the checkout has moved off it
during the run. When the checkout is on another branch or a detached HEAD, those steps run in a temporary
worktree on the trunk, which go-live creates and removes itself, and the checkout is left alone.

**Score:** 2

#### What makes this deploy extra special

A second session that switches the store checkout to another branch during a release no longer leaves the
release live and uncut. Before, recovering took a manual `git worktree add` and a `-ResumeFrom cut` run.

**Score:** 2

#### Pull Request

go-live runs cut, notify and sweep on the trunk, in a worktree when the checkout has moved

