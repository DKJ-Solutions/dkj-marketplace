## docs/4913-card-beside-container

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

Inbound #4913, reshaped by the owner the same day: a task card is always a chapter of a book (Container › Book › Chapter). The first version (a card beside its container) was built, disarmed in PR #4916 before merging, and replaced on this branch.

### CREATE

- [x] Ian's manual: the card bullet now says a card is always a chapter of a book. A card that fits no open story gets a new book under the right container, and the owner picks its colour. A new card is written by finding or creating its book first. The check never reports a card as content without an emotion, and it reports a card without `Book` or outside the dossier store. The #4908 topic subfolders are replaced by books. The archive holds only cards finished before they were chapters.
- [x] `inbox-sync` and `task-phases`: the write and yearly-copy placement are the book rule. `someday-round`, `tasks-to-dossier` and the two above: the read scope says cards sit only in book folders, plus the Tasks folder's archive folder.

### TEST

- [x] Docs only. Reviewed the diff against the reshaped issue, and checked that nothing of the first version or of the #4908 topic subfolders survives. The gates run in ship-pr.

### DEPLOY: docs/4913-card-beside-container

Lifehub: a task card is now always a chapter of a book (Container › Book › Chapter), never directly under a container and never beside a page outside the dossier store. A card that fits no open story gets a new book under the right container, and a card at a database's folder note becomes a chapter of a book under that database rather than going into a topic subfolder (#4908). The tasks store keeps no area folders. A card carries its book's emotion, and the check reports a card without `Book`. The change is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) and in `inbox-sync`, `task-phases`, `someday-round` and `tasks-to-dossier` (#4913).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner finds every task card as a chapter in a story, with its emotion and colour, instead of loose under containers or in a second tree of area folders.

**Score:** 3

#### Pull Request

Lifehub: a task card is always a chapter of a book
