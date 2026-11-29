## feat/4581-ai-radar-vault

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

Issue #4581: let `ai-radar` (check and inbox modes) write its AI dossier to a markdown vault as an
alternative to Notion, chosen by the settings. The settings lookup already reads the vault first (#4582);
the shape follows `notion-issues-sweep`'s vault mode (#4579).

### CREATE

- [x] `ai-radar/SKILL.md`: the settings name the store (a Notion page tree or a vault folder); the stop
  line covers a missing vault folder; writes in the vault are append-only file edits that leave the
  frontmatter alone; duplicate search is a local text search over the dossier folder; the recount points
  at `dossier-wordcount`'s counter until #4584 gives that skill a vault mode; the vault stays outside git.
- [x] `agenda-sync/settings-lookup.md`: the boundary line names `ai-radar` as covered since #4581.

### TEST

- [x] Description is 208 characters, under the 250-character listing cap (#4579's follow-up fix).
- [x] Merge-duplicates and append-only rules unchanged; only where the dossier is read and written moved.

### DEPLOY: feat/4581-ai-radar-vault

`ai-radar` in `dkj-subagents-lifehub` now also writes a life hub's AI dossier kept as markdown files in a
vault: it searches the dossier folder locally for duplicates and adds each item with an append-only edit
of the file, newest first, as before; the settings say which store holds the dossier
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/ai-radar/SKILL.md), #4581).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its AI dossier off Notion, and its scheduled `ai-radar` run keeps filling it from the
local vault.

**Score:** 3

#### Pull Request

ai-radar writes to a markdown vault, not only Notion

