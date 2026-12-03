## feat/4758-agenda-gift-ideas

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

Issue #4758: the `agenda` skill connects the Agenda to a gift-ideas store. Before a gift occasion it
proposes thinking of an idea when none is in favourite or bought; after a passed occasion it asks per
bought idea whether it was given, and only on the owner's word sets given and the date. Every store,
key and status name comes from the owner's settings. The idea is linked by its person relation (the
direction #4755 takes), or by an occasion relation where the store has one.

### CREATE

- [x] `agenda` step 0: the optional gift settings (store, person relation, status values, given-on key,
      occasion relation, extra gift occasions); without a store both gift steps are skipped
- [x] `agenda` step 2: a gift occasion inside the lead time reads its linked ideas, and with none in
      favourite or bought proposes thinking of one, optionally with Iris
- [x] `agenda` new step 4: after a passed occasion, ask per bought idea whether it was given; set given
      and the date only on yes. The yearly move is now step 5, and step 1's pointer follows
- [~] A step in `tasks-to-dossier` instead: dropped, the issue allows either skill and `agenda` already
      walks the dates and moves passed yearly ones on

### TEST

- [x] Diff read end to end: no outside reference to the agenda skill's step numbers (searched), step
      1's pointer moved to step 5. The gates run in ship-pr.

### DEPLOY: feat/4758-agenda-gift-ideas

Astrid's `agenda` skill now connects the Agenda to a lifehub's gift-ideas store, where the settings name
one: before a birthday or another gift occasion it proposes thinking of an idea when none is chosen or
bought yet, and after the date it asks for each bought idea whether it was given, setting *given* and
the date only on the owner's yes.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner's gift history fills itself as the birthdays pass, instead of staying empty.

**Score:** 3

#### Pull Request

The agenda skill asks for a gift idea before a birthday, and marks a gift as given after it

