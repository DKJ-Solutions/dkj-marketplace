## feat/4583-vault-placing-chain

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

Resolves #4583: the placing chain (Ian files, Onyx links) assumed Notion for search, rows, relations and
page splits. A hub moving its dossiers, updates and library to a markdown vault needs the chain to place
there too, chosen per consumer.

### CREATE

- [x] Ian's manual: a store rule (the consumer's facts name Notion or a vault per database, never both; a
  row is a markdown file with frontmatter, a relation a wikilink with path), and the vault form of the
  walk, the search before creating, the duplicate-name test, the library lookup and the split.
- [x] Onyx's manual: Sterke and Zwakke links as frontmatter wikilinks, and the orphan and dead-link check
  read over the files, reported with a proposed script since Onyx has no shell.
- [x] `settings-lookup.md`: its list of skills still on Notion no longer names #4583.
- [~] The two subagent defs: already store-neutral ("the lens says where it lives"), so left unchanged.

### TEST

- [x] Read the diff: additions only in the two manuals and one sentence in `settings-lookup.md`; no
  generated `shared:` block touched. The link and integrity checks run in ship-pr's gate.

### DEPLOY: feat/4583-vault-placing-chain

Ian and Onyx (`dkj-subagents-lifehub`) now place in a markdown vault as well as in Notion, per database as
the consuming hub's facts name it: a row is a file with YAML frontmatter, a relation a wikilink with path,
and Ian searches names, frontmatter and full text before creating
([Ian's manual](../../plugins/dkj-subagents/dkj-subagents-lifehub/manuals/specialist-04-03-manual.md), #4583).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its dossiers, updates and library off Notion one database at a time, without the
placing chain blocking the move.

**Score:** 3

#### Pull Request

The placing chain (Ian, Onyx) places in a markdown vault, not only Notion

