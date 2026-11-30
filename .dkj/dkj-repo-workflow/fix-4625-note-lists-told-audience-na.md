## fix/4625-note-lists-told-audience-na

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

#4625, decided by the owner on November 30, 2026 (option b): requesters stay told for every solved
task, and the cut's LEFT OUT comment names each audience-N/A entry that notify-live still tells. The
#943 inverse (an internal test drafted as an item) is already visible as an item the writer strips, so
it needs no change here.

### CREATE

- [x] `cut-release.ps1` (plugin copy and its `scripts/release/` mirror): in the task form, every
  non-audience entry that is not withheld and not held from the live push has its PR's issues read
  with the same predicate as the audience entries. Each one carrying a solved, task-linked issue gets a
  LEFT OUT line `<name> -- audience N/A -- notify-live still tells its task: #n`. No item is added.
- [x] notify-live's SKILL.md step 4: the wrong "the release notes and the tasks agree on who was told"
  sentence is replaced by what the cut actually does.
- [x] `dkj-repo-workflow-bwj.tests.ps1`: source assertions pin the new line, the tier check, and that
  the block adds no item.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1` (1100 asserts) and `cut-release-guardrail.tests.ps1` (134)
  pass on the working copy; `ship-pr` runs the full gate.

### DEPLOY: fix/4625-note-lists-told-audience-na

A cut that drafts the audience note in task form now names, in its `LEFT OUT OF THIS SECTION`
comment, every entry outside the audience tier whose PR carries a solved, task-linked issue:
`<name> -- audience N/A -- notify-live still tells its task: #n`. Before, notify-live told those
requesters while the note neither listed them nor said it had left them out. Nobody stops being
told. notify-live's skill page no longer claims the note and the tasks agree.

**Score:** 2

#### What makes this deploy extra special

For the owner of a BWJ store: the draft release note now shows which requesters `notify-live` will
tell about work the note leaves out. Before, you only found out after posting, when the two disagreed.

**Score:** 2

#### Pull Request

Audience note lists each audience-N/A entry notify-live still tells

