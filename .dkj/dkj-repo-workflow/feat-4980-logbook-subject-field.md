## feat/4980-logbook-subject-field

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

#4980 carries the owner's decision of 2026-12-09 (on #4966): every Logbook note names its subject in a
relation field. The issue assumed #4966 put the rule in Ian's manual; its PR #4973 does not, so this
branch adds the rule there too.

### CREATE

- [x] Ian's manual: a new bullet, *Every Update names its subject in a relation field*, beside the #4920 Dossier bullet.
- [x] `tasks-to-dossier`, `log-mental-block` and `inbox-sweep` name the subject field they set on the note they write.
- [x] `vault-check`'s `check-links.ps1` gains opt-in `-LogbookFolder` (with `-SubjectProperty`, `-IssueProperty`, `-IssuesFolder`) and the findings `logbook-no-subject`, `logbook-issue-outside` and `logbook-issue-in-body`; its page documents them.

### TEST

- [x] `vault-check.tests.ps1` gains the logbook cases (subject present, weak or body link only, Folder or strong link, Issue into the issues folder or at its `.base`, body-linked issue, opt-in, refusals): 45 passed, 0 failed.

### DEPLOY: feat/4980-logbook-subject-field

Ian's manual now states that every Logbook note (Update) names its subject in a relation field
(Dossier, Person, Issue, Story, Supplier, the strong links or Folder), and the three skills that write
Logbook notes (`tasks-to-dossier`, `log-mental-block`, `inbox-sweep`) say which one they set (#4980).

**Score:** 2

#### What makes this deploy extra special

A life hub's owner can now run `vault-check` with `-LogbookFolder` to list every Logbook note without a
subject, which drops out of every story's Logbook table, plus an `Issue` link that does not land on an
issue note and a subject-less note that links an issue only in its body.

**Score:** 3

#### Pull Request

lifehub: every Logbook writer sets its subject field, and vault-check reports one without

