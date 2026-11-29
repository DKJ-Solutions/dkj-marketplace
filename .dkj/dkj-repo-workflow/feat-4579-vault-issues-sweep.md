## feat/4579-vault-issues-sweep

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

Resolves #4579: `notion-issues-sweep` read and wrote a Notion database only. A life hub moving to a
markdown vault keeps its Issues as one file per issue with YAML properties, so the sweep must work on that
store too. Chosen: extend the one skill rather than ship a sibling, because the procedure is identical and
only the read and the writes differ; the skill keeps its name, so no command a consumer types changes.

### CREATE

- [x] `skills/notion-issues-sweep/SKILL.md`: the settings name the store (a Notion database and view, or
  a vault folder and file-name pattern); fetch reads the open files locally in the vault; close is one file
  edit; a new issue is a new file with the next number; no-access stop covers a missing folder.
- [x] `skills/agenda-sync/settings-lookup.md`: its boundary line names this skill as the first to work on
  either store.

### TEST

- [x] Read the diff: the procedure (verify, fix, close, one question for the owner, report) is unchanged;
  only steps 0 and 1 and the write instructions name the two stores. No path, ID or personal value in the
  plugin. Link and integrity checks run in ship-pr's gate.

### DEPLOY: feat/4579-vault-issues-sweep

`notion-issues-sweep` in `dkj-subagents-lifehub` now also works off a life hub's Issues kept as markdown
files in a vault: it reads the open files locally, closes an issue with one file edit, and files a new
issue as a new file with the next number; the settings say which store holds them
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/notion-issues-sweep/SKILL.md), #4579).

**Score:** 3

#### What makes this deploy extra special

A life hub that moved its Issues to a vault drops its local bridge skill and sweeps them with the shared
one, without Notion's hourly quota.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: issues sweep on a markdown vault, not only Notion
