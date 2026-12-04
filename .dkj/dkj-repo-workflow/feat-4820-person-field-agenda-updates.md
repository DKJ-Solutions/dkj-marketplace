## feat/4820-person-field-agenda-updates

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

#4820: after #4819 put people in a People store, Agenda and Updates rows about a person link that
person's People page in a separate person field beside Dossier. The three skills learn that field as
an optional setting; without it nothing changes.

### CREATE

- [x] `agenda-sync`: the optional person field in the settings and the column list; never overwritten, left empty on a new row
- [x] `agenda`: follows the person field to the People page for the lookup, the gift ideas and the present note; falls back to `Wie`
- [x] `inbox-sweep`: an Update about a person links the People page in the person field and the story in Dossier
- [x] Ian's manual: the contact-moment rule names the person field

### TEST

- [x] The four gates run through open-pr

### DEPLOY: feat/4820-person-field-agenda-updates

The lifehub's `agenda-sync`, `agenda` and `inbox-sweep` skills read an optional person field on Agenda and Updates rows, beside Dossier: it links the People page of the person a row is about, so a birthday's gift lookup and a contact moment's Update reach the person rather than a dossier ([#4820](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4820)).

**Score:** 2

#### What makes this deploy extra special

A hub that keeps people in a People store gets its birthdays and contact moments linked to the person's page by the shared skills, instead of a person dossier that no longer exists.

**Score:** 2

#### Pull Request

agenda-sync, agenda, inbox-sweep: a person field beside Dossier
