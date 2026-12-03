## docs/4778-empty-idea-dossier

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

Issue #4778 (inbound): a consumer hub carried skeleton child dossiers with one word of text and
status *Idea*, and the owner ruled that a dossier exists only once something is in it. Verified: Ian's
manual carries #4756 (an empty intermediate layer does not exist) and nothing at leaf level. The ask's
optional half, a validator check, is not taken here: the vault check script of #4773 is in flight on
its own branch and is the place for it. Small-change lane: one manual, one rule.

### CREATE

- [x] Ian's manual: a new rule beside #4756 -- no dossier without content, an existing empty *Idea*
  dossier becomes a line in its parent's text and is archived, not deleted; a person dossier (#4779)
  and a dossier embedding a table or view are not empty

### TEST

- [x] The rule sits directly under #4756's and points back at it; the manual's lint runs in ship-pr's
  gate

### DEPLOY: docs/4778-empty-idea-dossier

Ian's manual now holds that a dossier exists only once something is in it: an idea for a topic is a
line in its parent's text or a task card, and an existing empty *Idea* dossier (no children, next to no
text) has its name moved to its parent's text and is archived, not deleted. A person dossier and a
dossier embedding a table or view are not empty.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner no longer finds Ian creating skeleton dossiers ahead of time, which look like topics in
the file explorer while holding nothing, and Ian tidies the ones already there.

**Score:** 2

#### Pull Request

Ian: a dossier exists only once something is in it

