## feat/4773-vault-check-script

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

#### Issue

[#4773](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4773): Onyx (04-04) has no shell, so on a
vault store the orphan and dead-link check never ran. Split off #4763, whose PR #4772 ships `vault-move`.
Built as its own skill, `vault-check`, so this branch does not run through #4772 landing first.

### CREATE

- [x] `skills/vault-check/check-links.ps1`: read-only; dead wikilinks in the two frontmatter link
      properties (`-AllLinks` adds the body), orphans over `-NodeFolder` (no live strong link in or out)
- [x] `skills/vault-check/SKILL.md`, Onyx's manual and subagent: the check is named as owed, the main
      thread runs it
- [x] Review (Victor, Edith, Sebastian): a suffix index where the shortest path wins, memoised lookups,
      pruned dot-folders and reparse points, the escaped pipe, a body scan outside frontmatter and code,
      control characters replaced in the output; text fixes on the skill page and subagent
- [x] Skill-description budget: `task-phases` and `dossier-wordcount` shortened so this skill and
      `vault-move` both fit; the budget itself filed as #4774

### TEST

- [x] `scripts/tests/vault-check.tests.ps1` (16 asserts, green), registered in `suite-groups.json`
- [x] `check-plugin-integrity.ps1`: 0 errors (skill descriptions 9,854 of 10,000)

### DEPLOY: feat/4773-vault-check-script

A lifehub vault gets its orphan and dead-link check: the new `vault-check` skill reads the vault's
frontmatter and lists every wikilink whose target file does not exist and every node with no live
strong link, writing nothing. Onyx names the check as owed in his deliverable and the main thread runs
it, since he has no shell.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a markdown vault now learns which notes hang loose in the brain and which links point
nowhere, a check that until now silently never ran there.

**Score:** 3

#### Pull Request

A lifehub vault-check script lists dead wikilinks and orphan nodes

Plugins: dkj-specialists-lifehub
