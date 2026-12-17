## docs/5251-file-name-shows-folder

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

Inbound #5251: a consumer hub adopted "a note's file name shows which folder it is in". Verified on
pickup: Ian's manual has naming rules per kind of page and *No path holds the same name twice*, but no
rule that ties a naming form to one folder. The issue's optional vault-check report is left out of
this branch: it is script work, and the manual rule stands without it.

### CREATE

- [x] Ian's manual (specialist-04-03): a bullet after *No path holds the same name twice*, with the
  folder-creation and note-placement checks.

### TEST

- [x] Doc-only change; `ship-pr`'s gates (plugin integrity, links) judge it.

### DEPLOY: docs/5251-file-name-shows-folder

Ian's manual now carries the rule that a note's file name shows which folder it is in: each folder
names its own naming form in its `_rules.md`, a new folder's form is checked against the others before
it takes notes, and a note whose name fits another folder's form is misplaced or misnamed (#5251).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees Ian ask for a naming form when he creates a folder, and flag a note whose name
belongs to another folder.

**Score:** 3

#### Pull Request

Ian: a note's file name shows which folder it is in
