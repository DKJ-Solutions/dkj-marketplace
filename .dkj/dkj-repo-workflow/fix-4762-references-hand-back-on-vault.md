## fix/4762-references-hand-back-on-vault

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

Issue #4762 (inbound): Fiona, Hugo and Rutger are told to write their references themselves, but have
no `Write` or `Edit`, so on a markdown-vault store they cannot. Verified against the tree: the
shared `knowledge-lookup` block already had a fallback (*where your tools cannot reach the store,
hand the row back*), and Rutger's step 6 and manual named Ian as the placer. What failed is the
wording: *reach* reads as satisfied by `Read` and `Grep` on a vault, and Rutger's description, his
step-6 summary line and two manual lines stated the rule without the fallback. The issue's option (a)
is taken: no new tool.

### CREATE

- [x] `specialist-shared/knowledge-lookup.md`: *where your tools cannot write to the store, hand the
  row back* as a block at the end of the deliverable, for whoever places the material; reading a store
  is not writing it, and a vault takes a row only through `Write` or `Edit`
- [x] `build-agent-defs.ps1` regenerated the block into the 13 subagents that carry it
- [x] Rutger's subagent (description, step 6, the line on his one store) and manual (four lines) say
  *where his tools can write to it*, so none of them contradicts the fallback
- [x] Security look (Sebastian) and copy edit (Edith) on the diff

### TEST

- [x] Grep over `plugins/dkj-specialists` for the absolute wording (`writes himself`,
  `write yourself`, `cannot reach the library`): every hit now carries the condition
- [x] The shared-block drift check runs in ship-pr's gate (`check-plugin-integrity.ps1` check 7)

### DEPLOY: fix/4762-references-hand-back-on-vault

A specialist told to keep its references itself (the shared `knowledge-lookup` block, and Rutger's
own pages) now hands a row back to whoever places its material when it cannot **write** to the store,
and the text says plainly that a markdown vault is such a store for a specialist without `Write` or
`Edit`. Before, *cannot reach* read as satisfied by being able to read the vault.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose References store is a vault gets new reference rows from Fiona, Hugo and Rutger
handed to Ian to place, as the playbook now says, without a repo lens having to override the shared
instruction.

**Score:** 2

#### Pull Request

A specialist without a file tool hands its reference rows back on a vault store

