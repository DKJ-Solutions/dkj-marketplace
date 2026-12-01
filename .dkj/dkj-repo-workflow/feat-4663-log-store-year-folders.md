## feat/4663-log-store-year-folders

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

Inbound #4663: on a markdown vault, a store that only ever grows (Updates) is written into
`<store>/<year>/`, and every read of it is recursive one level deep. One rule in Ian's manual, the
writers and readers pointing at it. Docs only; no script reads a vault.

### CREATE

- [x] Ian's manual: new vault rule *A log store is written into year folders*; the consulting walk's
      updates query reads the year folders; *A vault write stays in its folder* allows a log store's
      year folder as a target.
- [x] `inbox-sweep`: the search step reads a log store's year folders; a new Update goes in its year
      folder.
- [x] `vault-schema.md`: a log store's year folder counts as the database's folder.
- [~] `settings-lookup.md`: unchanged -- it locates settings files and names no store folder, so the
      issue's "if a store's folder is named there" does not apply.

### TEST

- [x] Grep: no mirrored copy of the changed manual passages elsewhere in the tree.
- [x] The gates run in `ship-pr`.

### DEPLOY: feat/4663-log-store-year-folders

On a markdown vault, the lifehub writers now put a log store's rows (the updates store always, and any
store the consumer's facts name as one) into `<store>/<year>/` folders, and every deduplication or
"already in the hub?" read covers the store folder plus its year folders. Existing flat rows stay where
they are. The rule lives once in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md);
[`inbox-sweep`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sweep/SKILL.md) and
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)
point at it (#4663).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a markdown vault sees new Updates land in year folders from the next inbox sweep,
which keeps the file explorer readable; a Bases table over the folder is unaffected.

**Score:** 3

#### Pull Request

Lifehub vault writers put a log store's rows in year folders

