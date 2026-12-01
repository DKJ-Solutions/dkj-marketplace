## feat/4693-references-topic-field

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

Inbound #4693: a consumer's references store gained one topic select. Carry the rule in the shared
`knowledge-lookup` block (every specialist that adds rows) and in Ian's placing rule, generically, so
the consumer's rules page can shrink to a reference.

### CREATE

- [x] `specialist-shared/knowledge-lookup.md`: where the store keeps a topic field, each new row gets
  exactly one value from its rules page; an unknown topic is added there first; the field is the future
  folder split.
- [x] Ian's manual (`specialist-04-03-manual.md`): he checks that field when placing, and the folder
  stays flat until the lookups read subfolders.
- [x] `build-agent-defs.ps1` regenerated the eight agent defs carrying the block.

### TEST

- [x] The gates run through `open-pr` / `ship-pr`.

### DEPLOY: feat/4693-references-topic-field

The shared `knowledge-lookup` block ([`knowledge-lookup.md`](../../plugins/dkj-specialists/specialist-shared/knowledge-lookup.md))
now says that where a references store keeps a topic field, every new row gets exactly one value from the
list on the store's rules page, an unknown topic is added there first, and that field is what the folder is
later split on. Ian's manual ([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md))
checks the field when he places a source, and keeps the folder flat until the lookups read subfolders.

**Score:** 2

#### What makes this deploy extra special

A hub that adds a topic field to its references no longer has to state the rule on its own rules page:
every specialist that adds a source follows it from the shared block.

**Score:** 2

#### Pull Request

A new References row gets exactly one topic value, the future subfolder

Plugins: dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-lifehub

