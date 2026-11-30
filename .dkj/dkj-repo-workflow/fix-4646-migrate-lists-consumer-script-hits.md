## fix/4646-migrate-lists-consumer-script-hits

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

Issue #4646: `migrate-team-family` rewrites settings, `CLAUDE.md`, the seam, the rules and
`repo-config.ps1`, but not a consumer's other scripts. Both BWJ store migrations hit code there that named
`dkj-subagents-shopify` or `.claude\specialists\` (backslash form), and one store's gate went red after
the move. The fix lists those lines; it does not rewrite them, because a plugin floor keeps old ids on
purpose.

### CREATE

- [x] `migrate-team-family.ps1` step 2b: after the rewrite, scan the tracked `*.ps1` and workflow files
  for a quoted `dkj-subagents-<team>` id and for `.claude/specialists` in either slash form. Each hit
  prints as `[REVIEW] <file>:<line>`. The scan is read-only, runs in a dry run too, and skips with a note
  outside a git checkout.
- [x] The `sync-roster` SKILL page and the script header name the step and say why it lists instead of
  rewriting.

### TEST

- [x] `migrate-team-family.tests.ps1` has a new section with a tracked script that names the old id, a
  tracked suite that uses the backslash seam path, and an untracked copy. In both the dry run and
  `-Apply`: both tracked hits are listed, the untracked file is not, `repo-config.ps1` is not listed,
  and every file stays byte-identical. Result: 49 passed, 0 failed.

### DEPLOY: fix/4646-migrate-lists-consumer-script-hits

`migrate-team-family` now lists every line in a consumer's tracked scripts and workflows that still names
a `dkj-subagents-*` id or the old `.claude/specialists` seam path, in either slash form, as
`[REVIEW] file:line`. A consumer finds those leftovers before its gate goes red, not after.

**Score:** 2

#### What makes this deploy extra special

A maintainer migrating a repo sees which of their own scripts still call the old plugin id, a call that
silently finds nothing once only the new plugin is installed.

**Score:** 1

#### Pull Request

migrate-team-family lists a consumer's own scripts that still name an old team id or seam path

