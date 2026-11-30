## fix/4611-go-live-verify-json-equal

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

#4611 (inbound, measured on a store release): go-live's verify compares raw blob hashes, so a JSON
template or section group Shopify re-serialised, or from which it dropped a setting equal to its
schema default, can never match. The run polled 15 minutes and needed a manual `-AcceptUnverified`.

### CREATE

- [x] `go-live-rules.ps1`: JSON theme path test, comment-stripping parse, deep key-order-free compare,
      schema-default extraction, default-tolerant compare (`Compare-GoLiveThemeJson`)
- [x] `go-live.ps1` verify: a hash mismatch on a JSON theme file is re-checked as JSON against the
      promoted blob (read as raw UTF-8), schemas from the promoted commit; matches leave the mismatch
      list and are named in a `NOTE`, with every default-dropped setting
- [x] `skills/go-live/SKILL.md` row 5 says so

### TEST

- [x] `scripts/tests/bwj-go-live.tests.ps1`: new #4611 section (reformatted, reordered, real difference,
      array order, unparsable, dropped default at section and block level, dropped non-default,
      unreadable schema, settings_data strict, type mismatch) -- 76 pass, 0 fail run alone
- [x] the full gate runs in `ship-pr`

### DEPLOY: fix/4611-go-live-verify-json-equal

go-live's verify step reads a JSON theme file Shopify rewrote as live, so a store release no longer
stalls on a 15-minute poll that cannot pass (#4611).

**Score:** 2

#### What makes this deploy extra special

A BWJ store's go-live no longer burns its 15-minute verify poll on JSON templates and section groups
Shopify rewrote: a file equal as JSON, or equal but for settings Shopify dropped at their schema
default, counts as live and is named in a `NOTE`, so `-AcceptUnverified` is left for files that
really differ (#4611).

**Score:** 3

#### Pull Request

go-live verify: accept JSON templates Shopify rewrote

