## docs/4765-store-neutral-manuals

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

Issue #4765 (inbound): Astrid's manual describes `agenda-sync` and `inbox-sweep`, and Hugo's
`log-mental-block`, as Notion-only, though since #4580, #4582, #4585 and #4586 each works on a
markdown vault and reads its settings vault-first. Verified: all three SKILL.md pages name the vault
and point at `agenda-sync/settings-lookup.md`. Small-change lane: two manuals, three sentences.

### CREATE

- [x] Astrid's manual: `agenda-sync` keeps *the hub's Agenda (Notion or a vault)* in step, settings
  found as `settings-lookup.md` says; `inbox-sweep` files into *their hub (Notion or a vault)*
- [x] Hugo's manual: `log-mental-block`'s settings sit in *the owner's hub (Notion or a vault)*, found
  as `settings-lookup.md` says

### TEST

- [x] The relative link `../skills/agenda-sync/settings-lookup.md` resolves from `manuals/`; the
  link check runs in ship-pr's gate

### DEPLOY: docs/4765-store-neutral-manuals

Astrid's and Hugo's manuals now describe `agenda-sync`, `inbox-sweep` and `log-mental-block` as
working on the hub whichever store it is (Notion or a markdown vault), with their settings found as
`settings-lookup.md` says, instead of as Notion-only.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose hub is a vault no longer has Astrid or Hugo conclude from their own manual that
these skills need Notion, and stop or look for Notion instead of running them.

**Score:** 2

#### Pull Request

Astrid's and Hugo's manuals describe the vault-capable skills store-neutrally

