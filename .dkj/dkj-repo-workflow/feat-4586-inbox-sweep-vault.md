## feat/4586-inbox-sweep-vault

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

Resolves #4586: `inbox-sweep` searched, wrote and verified in Notion only, so a life hub moving its
databases to a markdown vault could not keep its inbox gate. Chosen: the settings name each destination
database's store (a Notion data source or a vault folder), and only the search before placing, the write
target and the verify step differ. Placing itself is the chain's (#4583). The boundary line in
`settings-lookup.md` is left alone here: three parallel vault branches edit that same line, and a fourth
edit would only add a conflict.

### CREATE

- [x] `skills/inbox-sweep/SKILL.md`: per-database store in the settings; the stop line needs Notion only
  for a destination kept there; the search before placing reads a vault folder's names, frontmatter and
  text; the verify-before-archive step re-reads the written file; deletes are barred in the vault too;
  the report names the file.

### TEST

- [x] Read the diff: the procedure (sort, place through the chain, verify then archive, the decision
  label) is unchanged; only the store-specific reads and writes name the vault. No path, ID or personal
  value in the plugin. The description is 191 characters, under the 250 cap. Link and integrity checks
  run in ship-pr's gate.

### DEPLOY: feat/4586-inbox-sweep-vault

`inbox-sweep` in `dkj-subagents-lifehub` now also works with a life hub whose databases sit in a markdown
vault: it searches the vault folder before placing, re-reads the written file before it archives a
thread, and needs Notion only for a destination still kept there; the settings say which store holds
each database ([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/inbox-sweep/SKILL.md), #4586).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its dossiers, Agenda or tasks out of Notion one at a time and keep sweeping its inbox
to zero, with the archive gate still proving each fact landed.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: inbox-sweep verifies against a markdown vault, not only Notion