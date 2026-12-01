## docs/4686-split-language-layers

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

Issue #4686: `.claude/rules/language-layers.md` (17,570 B) loaded on every script, hook or `.github`
edit, while most of it was about script encoding or the CI ruleset's history. Split by when it is
needed. The encoding rules cite this repo's own checks and libs, so their home is a path-scoped rule
here rather than the portable manual.

### CREATE

- [x] `.claude/rules/language-layers.md` keeps only the per-layer language rules and their
  exceptions (8,066 B) and points to the two new homes.
- [x] `.claude/rules/script-encoding.md` (new, `paths: **/*.ps1`): the emit rule (ASCII, code
  points, check 27) and the read rule (console code page, `core.quotePath`, `--show-cdup`, the
  gate green/red paragraphs), every fact and issue number kept.
- [x] Sylvester's lens: new section on the ruleset enforcing the CI gate, holding the
  `main-ci-poort` rename and the transfer/bypass/`strict` history.
- [x] Script comments and docstrings that cited `language-layers.md` for an encoding rule now cite
  `script-encoding.md` (root copies and plugin mirrors alike); the ones about language stay.

### TEST

- [x] Every plugin mirror touched stays byte-identical to its root copy, and no `.ps1` gained a
  non-ASCII character; the full gates run in `ship-pr`.

### DEPLOY: docs/4686-split-language-layers

The repo's language rule now holds only the language rules (8 KB, down from 17.5 KB); the script
encoding rules have their own rule, loaded for `.ps1` files, and the CI ruleset's history moved to
the system administrator's lens (#4686).

**Score:** 2

#### What makes this deploy extra special

N/A -- these are this repo's own rules and lens; nothing a plugin user takes changes.

**Score:** N/A

#### Pull Request

Split language-layers.md: script-encoding rules and ruleset history move out

