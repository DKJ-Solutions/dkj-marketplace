## feat/4736-knowledge-lookup-for-five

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

### CREATE

- [x] The `knowledge-lookup` block in the subagent defs of Ian (04-03), Onyx (04-04), Astrid (02-10),
  Paula (02-09) and Auden (06-30), built by `build-agent-defs.ps1`. The whole block, write half
  included: its own "hand the row back" branch already covers Astrid and Paula, who have no Write.
- [x] The block's canon step reads as conditional: none of the five has a canon page, so a specialist
  whose plugin ships no `knowledge/` file starts at its references instead of looking for one.
- [x] README: the block's circle now names the life-hub workers without a canon page, in its three
  places.
- [~] measure-references: nothing to change -- it counts the References line per agent type from the
  transcripts, whoever carries the block, so the five are counted once they report it (#4550).

### TEST

- [x] The build reports every def in sync after the change; the gates run in ship-pr.

### DEPLOY: feat/4736-knowledge-lookup-for-five

Ian, Onyx, Astrid, Paula and Auden now carry the `knowledge-lookup` block, so in a life hub they read
the references linked to them before going to the web, and end with the `References:` line
measure-references counts
([`knowledge-lookup.md`](../../plugins/dkj-specialists/specialist-shared/knowledge-lookup.md), #4736).
A specialist without a canon page starts at its references.

**Score:** 3 -- a life-hub user who linked references to these five sees them used the first time one
of them works on a question those references answer.

#### What makes this deploy extra special

Rows a life-hub owner links to these specialists (the Obsidian help pages, for one) now reach their work
instead of sitting unread.

**Score:** 2

#### Pull Request

knowledge-lookup for Ian, Onyx, Astrid, Paula and Auden
