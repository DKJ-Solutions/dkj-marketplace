## feat/4585-mental-block-vault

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

Issue #4585: let `log-mental-block` write each moment (the Momenten row and its chapter) to a markdown
vault as an alternative to Notion, chosen by the settings. The settings lookup already reads the vault
first (#4582); the shape follows `notion-issues-sweep`'s vault mode (#4579).

### CREATE

- [x] `log-mental-block/SKILL.md`: the settings name the store; in the vault a moment is one file in a
  folder, its columns as frontmatter and the chapter as its body; the file name drops the stamp's `:`,
  which Windows refuses, while the *Moment* key keeps it; the stop line covers a missing folder; the
  Agenda and Tasks stay wherever the settings name them; the vault stays outside git.
- [~] `agenda-sync/settings-lookup.md`'s boundary line is left alone: the open #4591 edits the same
  lines, and every sibling branch would collide there. Filed as #4595.

### TEST

- [x] The steps, the measurements and the follow-up are unchanged; only where they are written moved.

### DEPLOY: feat/4585-mental-block-vault

`log-mental-block` in `dkj-subagents-lifehub` now also keeps its journal in a markdown vault: each stuck
moment is one file in a folder the settings name, its numbers as frontmatter and its chapter as the body;
the steps and the follow-up are unchanged
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/log-mental-block/SKILL.md), #4585).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its Momenten journal off Notion without losing the stuck button.

**Score:** 3

#### Pull Request

log-mental-block writes to a markdown vault, not only Notion

