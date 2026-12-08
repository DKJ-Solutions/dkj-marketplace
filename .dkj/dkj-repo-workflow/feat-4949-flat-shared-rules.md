## feat/4949-flat-shared-rules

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

Inbound #4949 (follow-up to #4947). Verified on pickup: the #4856 parent-schema lookup in
`vault-schema.md` only adds inherited fields beside a database's own file and never stands in for it,
and #4947's flat-shape rule still read "each folder has a `_rules.md`". Both halves of the ask stand.

### CREATE

- [x] Ian's manual: the flat-shape rule now reads that every folder holding notes falls under exactly one `_rules.md`, its own or the nearest one above that states it covers all subfolders; recognising the shape no longer assumes a file per folder.
- [x] `vault-schema.md`: under the flat shape, a folder with no `_rules.md` of its own takes the nearest one above it (within the hub) that states it covers all subfolders; the container tree keeps no such fallback.
- [x] `settings-lookup.md`: the hub-shape line matches.

### TEST

- [x] Docs-only change: no script reads `_rules.md` for a schema (`check-links.ps1` only excludes it as a node), so there is nothing to test beyond the gates `ship-pr` runs.
- [x] Copy edit (Edith) and security look (Sebastian) on the diff.

### DEPLOY: feat/4949-flat-shared-rules

Lifehub skills that read a schema now accept one shared `_rules.md` for a group of folders in a flat,
question-driven hub ([#4949](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4949)): a folder
without its own file uses the nearest one above it that says it covers all its subfolders. Hubs on the
default container tree are unchanged.

**Score:** 2

#### What makes this deploy extra special

A flat hub whose parent folders each carry one schema for all their subfolders no longer has to
duplicate that file per subfolder for the lifehub skills to find it.

**Score:** 2

#### Pull Request

lifehub: in a flat hub, one parent _rules.md may cover all subfolders

