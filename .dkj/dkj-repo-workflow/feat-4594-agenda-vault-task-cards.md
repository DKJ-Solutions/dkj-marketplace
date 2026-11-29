## feat/4594-agenda-vault-task-cards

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

Resolves #4594. Decision on the issue (November 29, 2026): Tasks moves to the vault as well, so a vault
Agenda gets a vault-to-vault card path, with the duplicate check on the card's link instead of a Notion
back-relation. Follows the vault conventions the lifehub already uses (a row is a file, a relation is a
frontmatter wikilink with its path; keys read from existing files, never assumed).

### CREATE

- [x] `agenda` step 0: read the Tasks settings per store (Notion data source + relation + back-relation, or vault folder + file-name pattern + link key).
- [x] `agenda` step 3: a vault Agenda writes its card as a file in the Tasks folder, linked by wikilink; mixed stores and an empty Tasks folder create no card and say so in one line.
- [x] `agenda` step 3: the vault duplicate check reads the Tasks files whose link key points at the Agenda file, with the same occurrence span.

### TEST

- [x] Documentation-only change to a skill page; the gates in `ship-pr` (plugin integrity, suites) prove its shape. No script changed.

### DEPLOY: feat/4594-agenda-vault-task-cards

`/agenda` creates a task card again when the Agenda lives in a markdown vault: the card is a file in the
vault's Tasks folder, linked to the Agenda file by a frontmatter wikilink, and a second run finds it
through that link instead of creating a duplicate
([`agenda`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/agenda/SKILL.md), #4594).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose Agenda moved to the vault (#4580) got no task card from `/agenda` at all; once
their Tasks folder is named in the settings, accepted actions land as cards again.

**Score:** 3

#### Pull Request

agenda: task cards for a vault Agenda

