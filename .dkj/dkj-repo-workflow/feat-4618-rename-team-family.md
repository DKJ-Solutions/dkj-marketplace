## feat/4618-rename-team-family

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

Step 2 of #4618 (part of it, does not close it): the rename in the source. Every `dkj-subagents` name
becomes `dkj-specialists` (plugins, umbrella folder, this repo's seam), and `subagent-shared` becomes
`specialist-shared`. History is not rewritten, apart from link targets. Owner's choice (Dave, November 30,
2026): keep **deprecated stubs** under the five old names for one release, so a consumer that updates
before it migrates sees a notice instead of silently losing its team. Step 3 (the migration script the
stubs name) follows on its own branch and must land before the v8.0.0 cut.

### CREATE

- [x] `scripts/maintenance/rename-team-family.ps1`: one-off `git mv` + text replace, kept for the record. It leaves alone history, `consumers/*.json`, branch documents and every line already naming both spellings
- [x] Hand-written half: step 1's compatibility lines keep the legacy spelling (lint comment, roster-sessioncheck probe, bootstrap core-team fallback, their tests). `Get-TeamFamilyNames` writes `dkj-specialists` and the docstring says so. The #1698 history prose is corrected back to `dkj-subagents`
- [x] `plugin-payload-lib`: `dkj-subagents-<team>` is now the newest retired id of each team, `dkj-specialists-developers` included, and `plugins\dkj-subagents` is a probed family folder (Maikel's review note on #4618)
- [x] Release-history link targets follow the moved folders (the #4607 precedent); the prose stays as written
- [x] Five stubs under `plugins/dkj-subagents/`, listed in `marketplace.json`: no agents or skills, only a SessionStart `renamed-notice.ps1`. The alpha stub keeps `personas/specialist-01-01-persona.md` as a notice at the path every consumer imports
- [x] This repo migrated itself: seam `.dkj/dkj-specialists/`, `CLAUDE.md` import, `enabledPlugins`, `consumers/dkj-marketplace.json`
- [x] plugin mirrors rebuilt (`build-shared-scripts.ps1`)
- [~] `move-seam.ps1` reading its target from `Get-TeamFamilyNames`: moved to step 3, which generalizes it to move `.dkj/dkj-subagents/` too. The literal already names the new target

### TEST

- [x] `check-plugin-integrity` 0 errors; `check-script-contract` 0 errors; `check-roster-sync` red only on the clone-relative Chris import, expected until this machine's marketplace clone is refreshed past the merge
- [x] The 71 suites the rename touched: green after repairs to `check-report-lib`, `consumers`, `plugin-payload-lib`, `specialist-shared` and `teardown` (fixtures that meant the legacy name now build it explicitly)
- [x] New `team-family-stubs.tests.ps1` 65/0: one stub per team beside the real one, no payload, version lockstep, a notice naming old, new and the migration command (also run from the cache layout `<name>/<version>/`), and the alpha import path still resolving
- [x] Victor's review applied: the notice read the plugin name from its folder, which in the install cache is the version; it reads `plugin.json` now

### DEPLOY: feat/4618-rename-team-family

The specialist team family is renamed from `dkj-subagents` to `dkj-specialists`: the five team plugins,
their folder `plugins/dkj-specialists/`, the seam folder `.dkj/dkj-specialists/`, and the shared agent-def
blocks (`specialist-shared`). The old names stay listed for one release as deprecated stubs. A stub carries
no specialists, only a session notice that names the migration command. This is step 2 of #4618.

**Score:** 5

#### What makes this deploy extra special

**Every repo that runs the specialists has to act once, on a branch, after it takes this update.** The
team plugins have new names, so the `dkj-subagents-*` keys in `.claude/settings.json` now load a stub
that carries no specialists, and the `SPECIALISTS.md` import of Chris loads a notice instead of his body.
Nothing breaks silently: each stub says so at session start. What to do, in order:

0. Refresh the marketplace clone: `claude plugin marketplace update dkj-marketplace`.
1. Run the migration on a branch, a dry run first: `migrate-team-family.ps1` in the `sync-roster` skill
   of `dkj-specialists-developers` (the stub prints the full path). It rewrites the `enabledPlugins` keys,
   the absolute `@`-imports, the seam folder `.dkj/dkj-subagents/` to `.dkj/dkj-specialists/` with its
   `CLAUDE.md` import and roster path, and the quoted agent and skill names in the lenses and roster.
2. Install the new names: `claude plugin install dkj-specialists-alpha@dkj-marketplace --scope project`,
   the same for `dkj-specialists-developers` and every add-on team the repo enables. Then remove the
   `dkj-subagents-*` installs.
3. Rewrite any `permissions.allow` pattern that names `dkj-subagents`. An old pattern matches nothing,
   so the call starts asking for permission again.
4. Check that every `@`-import resolves: `check-roster-sync` names a dead one, which Claude Code skips
   silently.
5. In the Claude App, reinstall `dkj-specialists-alpha` in place of `dkj-subagents-alpha`.

**Score:** 5

#### Pull Request

Rename the team family dkj-subagents to dkj-specialists in the source (#4618 step 2)

