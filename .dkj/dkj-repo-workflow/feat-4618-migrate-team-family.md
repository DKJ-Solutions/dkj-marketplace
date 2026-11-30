## feat/4618-migrate-team-family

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

Step 3 of #4618 (part of it, does not close it): the consumer migration script that the deprecated
`dkj-subagents-*` stubs of step 2 (#4641) name. It must be in the v8.0.0 cut, because every stub notice
points at it. A dry run on the four local consumer checkouts showed all four still on the pre-#4607
seam `.claude/specialists/`, so the script calls `move-seam.ps1` itself and a consumer migrates in one
command.

### CREATE

- [x] `sync-roster/migrate-team-family.ps1`: refuses first (both `.dkj/` names, or an old and a new settings key of one plugin) before writing anything; moves `.dkj/dkj-subagents/` with `git mv`, or a pre-#4607 seam through `move-seam.ps1`; rewrites `settings.json`, `CLAUDE.md`, the seam's `.md` files, `.claude/rules/*.md` and the code lines of `repo-config.ps1`; checks every `@`-import resolves; prints the install and uninstall lines for plugins enabled `true`. A dry run unless `-Apply`. Runs from the marketplace clone
- [x] `move-seam.ps1` takes its target from `Get-TeamFamilyNames` (Maikel's review note on #4618)
- [x] `sync-roster` SKILL.md: the new section, and the "only one script writes `CLAUDE.md`" claim corrected
- [x] `team-family-stubs.tests.ps1` holds the stubs to the script they name
- [~] `consumer-sessioncheck` reporting a consumer on the old names: the stubs' own SessionStart notice already says it, in the session that needs it, so a second report would repeat it

### TEST

- [x] New `migrate-team-family.tests.ps1` 37/0: dry run writes nothing; apply moves (as a git rename), rewrites keys, imports and quoted names, keeps a repo-config comment (#3885), prints install lines only for `true`; a second run has nothing to do; both refusals write nothing; a stale clone's dead import fails the run; a pre-#4607 seam moves straight to the new name
- [x] `move-seam` 26/0, `team-family-stubs` 66/0, `check-plugin-integrity` and `check-script-contract` 0 errors
- [x] Dry run against the four local consumers (lifehub, recipes, smartwatchbanden, xoxowildhearts): every expected file named, the install lines right per team
- [x] Victor's review applied: the settings-key refusal moved before step 1 so it writes nothing, and the SKILL page says history prose is rewritten too

### DEPLOY: feat/4618-migrate-team-family

`migrate-team-family.ps1`, in the `sync-roster` skill, moves a repo from the old team-family names to
the new ones in one command. It moves the seam folder, rewrites the plugin keys in
`.claude/settings.json`, the `@`-imports and the agent and skill names in the roster and lenses, checks
that every import resolves, and prints the install lines. It is a dry run unless `-Apply`, and the
deprecated `dkj-subagents-*` stubs name it. This is step 3 of #4618.

**Score:** 4

#### What makes this deploy extra special

This is the command the 8.0.0 must-do list names. Run it on a branch from the root of the repo,
straight from the marketplace clone (`$HOME/.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/migrate-team-family.ps1`),
first without `-Apply`. A repo whose seam still sits in `.claude/specialists/` is moved in the same run.
Read the diff before committing: every line naming `dkj-subagents` is rewritten, prose that records it
as history included.

**Score:** 4

#### Pull Request

Add migrate-team-family: move a consumer from dkj-subagents to dkj-specialists (#4618 step 3)

