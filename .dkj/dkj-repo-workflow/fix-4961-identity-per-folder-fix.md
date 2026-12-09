## fix/4961-identity-per-folder-fix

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

Inbound #4961: the split-identity `[ERROR]` offered only machine-wide fixes, so a machine working in two
GitHub accounts at once could never end it. Verified on pickup: proposal 1 (claim by the commit identity)
already holds since #1315, in `claim-issue` and `open-pr`, so the report's "the claim writes the wrong
account" was stale. The error itself still stands: PRs, marker comments and filed issues go out under the
active `gh` account. So the severity stays and the fixes become per folder.

### CREATE

- [x] `check-git-identity.ps1` (and its byte-equal plugin mirror): the stale claim reasoning replaced by
  what still breaks, and the two ways out made per folder -- a repo-own `GH_CONFIG_DIR` in
  `.claude/settings.local.json` for `gh`, a repo-local `user.name` or an `includeIf "gitdir:"` block for
  git.

### TEST

- [x] `git-identity-gate.tests.ps1`: two asserts -- both ways out are per folder, and the stale claim
  sentence is gone. 52/52 locally.

### DEPLOY: fix/4961-identity-per-folder-fix

The split-identity session check no longer says the claim step writes the wrong account (it has claimed by
the commit identity since #1315), and it no longer offers only machine-wide fixes.

**Score:** 2

#### What makes this deploy extra special

A machine working in two GitHub accounts at once can now end the `git-identity-sessioncheck` error
without breaking the other account's sessions: the report prints a per-repo `GH_CONFIG_DIR` (set in
`.claude/settings.local.json`) for `gh`, and a repo-local `user.name` or a global
`[includeIf "gitdir:<folder>/"]` block for git, instead of `gh auth login` and a global `user.name`.

**Score:** 3

#### Pull Request

git-identity check: per-folder fixes for a machine working in two GitHub accounts

