## feat/4719-notebook-accept-trail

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

#### The decision

#4719, decided by the owner on December 2, 2026 (option 3): no technical gate on `accept-notebook -Apply`,
but a detective control. The session check lists the recent acceptance commits with their author, so an
acceptance the owner did not make is seen at the next session start.

### CREATE

- [x] `plugins/dkj-repo-workflow/hooks/notebook-sessioncheck.ps1`: list every `accept: notebook` commit
      among the last 200 commits of `origin/<trunk>` (date, author, subject, short hash; at most 6, the rest
      counted), in every state the check reports, author and subject stripped as foreign text.
- [x] The window is a commit count, not `--since`: a `--since` walk stopped at a backdated tip commit and
      hid the real acceptance below it (measured by the new test), and a backdated acceptance would have
      hidden itself.
- [x] `CONTRIBUTING-portable.md` (the notebook section) and the `accept-notebook` skill name the control.

### TEST

- [x] `scripts/tests/accept-notebook.tests.ps1`: no trail without acceptances; the acceptance is listed with
      its author while everything is in force; a backdated acceptance at the tip is listed and does not hide
      the one below it. 47/47 locally.

### DEPLOY: feat/4719-notebook-accept-trail

`accept-notebook -Apply` is the owner's act only in prose, so the `notebook-sessioncheck` session check
now lists every recent notebook acceptance (`accept:` commits among the last 200 on the trunk) with its
date and author. An acceptance nobody meant to make is visible at the next session start, ready to revert
(#4719).

**Score:** 2

#### What makes this deploy extra special

In a repo that keeps specialist notebooks, every session start now shows who accepted which notebook
recently. It prevents a failure that has not happened yet: an acceptance a session made without the
owner's word staying unseen.

**Score:** 1

#### Pull Request

notebook-sessioncheck lists recent notebook acceptances with their author
