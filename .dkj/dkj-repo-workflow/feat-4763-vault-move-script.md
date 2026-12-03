## feat/4763-vault-move-script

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

Issue #4763: Ian has no shell, so on a vault a move becomes a copy that leaves the original behind, and
a word count becomes a hand count. A `vault-move` skill carries one script that moves a note or a
dossier subtree and rewrites every wikilink carrying the old path, with a dry run; the main thread runs
it on a move Ian's deliverable names. Ian names owed moves and word counts instead of performing them.
Onyx and the orphan check stay out of scope.

### CREATE

- [x] `skills/vault-move/move-note.ps1` and `SKILL.md`: file or subtree move, wikilink rewrite (alias,
      heading, `.md` and embed forms, case-insensitive, bare-name links untouched), refusals, dry run
- [x] `scripts/tests/vault-move.tests.ps1`, registered in the `tools` group of `suite-groups.json`
- [x] Ian's subagent (working method point 4, deliverable line) and manual (the grouping move and the
      word-count write) name owed moves and counts instead of copying or hand-counting

### TEST

- [x] New suite run standalone: 27 passed, 0 failed; `check-plugin-integrity` and
      `check-script-contract` at 0 errors (the skill-description budget sits at 9,994 of 10,000).
      Script and diff read end to end. The full gate runs in ship-pr.

### DEPLOY: feat/4763-vault-move-script

The lifehub gains a `vault-move` skill: one script that moves a vault note or a dossier subtree and
rewrites every wikilink that carried the old path, with a dry run and refusals for anything that would
overwrite or leave the vault. Ian, who has no shell, now names each owed move and word count in his
deliverable for the main thread to run, instead of leaving a copy behind or counting by hand.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a vault no longer ends up with a duplicate note after Ian moves or archives a
dossier, and its links follow the move.

**Score:** 3

#### Pull Request

A vault-move script moves a note or subtree and rewrites its wikilinks, for agents without a shell

