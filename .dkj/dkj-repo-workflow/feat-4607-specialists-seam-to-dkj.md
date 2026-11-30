## feat/4607-specialists-seam-to-dkj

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

Resolves #4607. Decided on the issue (November 30, 2026): the seam leaves the protected path for
`.dkj/dkj-subagents/`, the `.dkj/<plugin>/` home #3870 adopted. One branch, as #3870 was: the resolver
answers the new folder first and falls back to the old one, so an unmoved consumer keeps working; this
repo moves its own folder with the new migration script; consumers follow through a release.

### CREATE

- [x] `Get-SeamPaths` resolves `.dkj/dkj-subagents/` first and falls back to `.claude/specialists/` (`Legacy`, `-Canonical`, the `Legacy*` properties); `Resolve-SeamRosterPath` reads a stale repo-config roster path through it; `Get-LensDirCandidates` also reads the old lens folder in a half-moved repo.
- [x] Every hardcoded path routes through the new location with the fallback: check-roster-sync, the always-on baseline, the teardown, the bootstrap fallback, check-plugin-integrity, sibling-divergence, the consumer dashboard and the Admin lens pages, repo-config, script-contract, docs-coverage.
- [x] `move-seam.ps1` in the sync-roster skill moves a consumer's folder (`git mv`) and repoints the CLAUDE.md import and the repo-config roster path; `roster-sessioncheck` prints a `[MOVE]` line while the old folder is there.
- [x] This repo moved its own folder with `move-seam.ps1 -Apply`; relative links into and out of the folder recomputed (history link targets included, their text kept); prose, manuals and agent defs name the new location; mirrors and the blueprint rebuilt.

### TEST

- [x] New `move-seam.tests.ps1` (dry run, apply, git rename, comment left alone, rerun, both folders refused, no seam); `check-report-lib.tests.ps1` section 1b covers the fallback and the roster-path resolver.
- [x] The 19 suites that named the old path moved to the new one and pass; check-plugin-integrity, check-roster-sync, check-script-contract, check-unfolded-entry and the always-on budget gate are green locally.

### DEPLOY: feat/4607-specialists-seam-to-dkj

The specialists seam moves from `.claude/specialists/` to `.dkj/dkj-subagents/`, out of Claude Code's
protected path, so editing a lens or the roster no longer prompts for permission. Every shared reader
still finds the old folder, and the `roster-sessioncheck` hook names the one command that moves it,
`move-seam.ps1` in the
[`sync-roster`](../../plugins/dkj-subagents/dkj-subagents-developers/skills/sync-roster/SKILL.md) skill
(#4607).

**Score:** 3

#### What makes this deploy extra special

A consumer's specialists folder leaves `.claude/` with one command, and from then on a lens or roster
edit no longer stops for a permission prompt that no allow rule could pre-approve. Nothing breaks before
the move: the old folder keeps working until you run it.

**Score:** 3

#### Pull Request

Move the specialists seam to .dkj/dkj-subagents/
