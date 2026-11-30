## fix/4620-notes-publish-refuses-draft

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

Issue #4620: at a store's v3.3.0 the audience note was published while it still carried the cut's
`<!-- DRAFT. ... -->` comment. The guard sits in `publish-page -Kind notes`, not in the builder:
Admin builds the same page locally, and that is where the draft gets reviewed, so a builder refusal
would break the review. Complements #4610's commit-subject check on its own release-day route. This
one reads the note itself, so it holds for every route that publishes.

### CREATE

- [x] `Test-BwjNoteIsDraft` (pure) and `Find-BwjDraftNotes` in `page-publish-rules.ps1`
- [x] `publish-page.ps1` refuses a notes publish naming every draft note, before `-DryRun`
- [x] `publish-page` SKILL.md states the refusal and the way out

### TEST

- [x] `bwj-page-publish.tests.ps1`: marker vs prose, the two-note fixture, the absent root, and the
      refusal sitting before `-DryRun` (232 pass, 0 fail standalone)

### DEPLOY: fix/4620-notes-publish-refuses-draft

`publish-page -Kind notes` (dkj-repo-workflow-bwj) now refuses to publish while any release note in
the set still carries the cut's `<!-- DRAFT. ... -->` comment. The refusal names each such note
(`3.x/3.3.0.md`) and the way out, and a `-DryRun` shows it too. The builder still renders drafts, so
Admin keeps showing them for review. See #4620.

**Score:** 1

#### What makes this deploy extra special

For a BWJ store maintainer: an unedited release-note draft can no longer go out on the public
notes page by accident. The publish stops, names the note, and says to finish the hand-written pass
first. Until now, raw issue titles and internal test items reached everyone holding the link.

**Score:** 3

#### Pull Request

BWJ notes publish refuses an audience note that still carries the cut's DRAFT marker

