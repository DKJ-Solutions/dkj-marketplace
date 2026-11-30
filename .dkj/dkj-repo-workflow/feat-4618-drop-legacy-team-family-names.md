## feat/4618-drop-legacy-team-family-names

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

Every consumer is on the dkj-specialists names, so the dkj-subagents stubs, the legacy prefix and the .dkj/dkj-subagents seam fallback go.

### CREATE

- [x] `Get-TeamFamilyNames` accepts `dkj-specialists` only; the seam resolver, Admin's lens folder, the roster hook, the bootstrap, the teardown and the always-on baseline stop probing `.dkj/dkj-subagents` / `dkj-subagents-alpha`.
- [x] The five `dkj-subagents-*` stubs, their `marketplace.json` entries and `team-family-stubs.tests.ps1` are removed.
- [x] The `[plugin-kind]` lint moves `dkj-subagents-*` into the retired-shapes group (accepted by name, held to no folder), as #1698 did for `dkj-team-*`.
- [x] Kept on purpose: the retired-id history in `plugin-payload-lib.ps1`, and `migrate-team-family.ps1` for a straggler (its text no longer promises a stub).
- [x] Tests that pinned the legacy names now pin their absence.

### TEST

- [x] The eight touched suites green locally (check-report-lib, always-on-budget, bootstrap-drift, dev-pages, specialist-shared, teardown, migrate-team-family, plugin-payload-lib); the full gate runs in open-pr.

### DEPLOY: feat/4618-drop-legacy-team-family-names

The last step of the team-family rename: the `dkj-subagents` compatibility layer goes now that no registered consumer carries the old names. The scripts recognise one family name again, and the five deprecated stub plugins leave the marketplace.

**Score:** 2

#### What makes this deploy extra special

A repo that still enables a `dkj-subagents-*` plugin no longer gets the stub's rename notice: the id resolves to nothing. Every registered consumer has migrated; a straggler migrates with `sync-roster`'s `migrate-team-family.ps1`, as before.

**Score:** 1

#### Pull Request

Drop the legacy dkj-subagents names and stubs (#4618 step 5)

