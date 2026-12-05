## docs/4856-shared-base-schema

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

Issue #4856 (feature-inbound): a consumer vault keeps one `_rules.md` above several page databases with
the shared base fields, their order, the page body shape and the folder-note shape. Writers, Ian and
Onyx have to read it.

### CREATE

- [x] `vault-schema.md`: a writer also reads the nearest `_rules.md` above the database folder; its
  fields are inherited, the database's own file wins on a conflict, the parent's order is the write order.
- [x] Ian's manual (04-03): base properties in the parent's order, present even when empty; body shape
  kept; a folder note takes the container shape.
- [x] Onyx's manual (04-04): the closing connections block lists every strong and weak link with a
  reason; a line without one is owed work.

### TEST

- [x] Diff read against the issue and its follow-up comment: all three asks are covered, the fallback
  with no schema file is unchanged, and no consumer path, value or name appears.
- [x] Gates: run by `ship-pr`.

### DEPLOY: docs/4856-shared-base-schema

Inside this repo, the writers' schema page gets one lookup more; nothing else moves.

**Score:** 1

#### What makes this deploy extra special

A life hub can keep one shared base schema above several page databases: the base fields, their order,
the page body shape and the folder-note shape. Writers now read the nearest `_rules.md` above a database
as inherited, with the database's own file winning on a conflict
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)).
Ian writes pages and folder notes in that shape, and Onyx treats a connection line without a reason as
owed work (#4856).

**Score:** 3

#### Pull Request

lifehub: a shared base schema above several databases

