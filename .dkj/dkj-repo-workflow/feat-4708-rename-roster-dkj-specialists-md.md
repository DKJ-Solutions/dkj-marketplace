## feat/4708-rename-roster-dkj-specialists-md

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

#4708: rename the consumer roster `.dkj/dkj-specialists/SPECIALISTS.md` to `dkj-specialists.md`. CLAUDE.md
imports it by path, so the rename and the import move in one change, and the old name keeps resolving
until a consumer migrates.

### CREATE

- [x] `Get-SeamPaths` names the inclusion after the family (`dkj-specialists.md`), and still resolves `SPECIALISTS.md` where it is the only one (the pre-#4607 `.claude/specialists/` always keeps the old name); `Resolve-SeamRosterPath` reads both names
- [x] bootstrap, teardown and `migrate-team-family.ps1` follow the resolved name; teardown recognises both import lines
- [x] new `sync-roster/rename-roster.ps1`: renames the file, the CLAUDE.md import line, the repo-config path and every relative link, in one dry-run-by-default run
- [x] `roster-sessioncheck` prints a `[RENAME]` line naming that command while the old name is the only one
- [x] this repo migrated with the script itself; docs, lenses, script contract, config blueprint and the baseline/snapshot JSON follow

### TEST

- [x] new `rename-roster.tests.ps1` (34 asserts, the hook line included); `check-report-lib`, `bootstrap-drift`, `teardown`, `config-blueprint` updated and green
- [x] the local gate through `open-pr`

### DEPLOY: feat/4708-rename-roster-dkj-specialists-md

The roster inclusion in this repo is now `.dkj/dkj-specialists/dkj-specialists.md`; every shared reader, the bootstrap and the teardown name it after the family, and tests pin both the new name and the fallback to the old one.

**Score:** 2

#### What makes this deploy extra special

The specialist roster a consumer carries is renamed from `.dkj/dkj-specialists/SPECIALISTS.md` to `dkj-specialists.md`, in line with the lower-case files beside it. Nothing breaks on update: the old name keeps loading, and `roster-sessioncheck` prints a `[RENAME]` line with the one command that renames the file, its `CLAUDE.md` import line, the repo-config path and the links to it together (`sync-roster/rename-roster.ps1 -Apply`, on a branch). A fresh `specialists-init` writes the new name.

**Score:** 3

#### Pull Request

Rename the consumer roster SPECIALISTS.md to dkj-specialists.md

Plugins: dkj-specialists-developers, dkj-repo-workflow

Closes #4708