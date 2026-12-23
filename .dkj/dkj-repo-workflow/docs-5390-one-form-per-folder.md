## docs/5390-one-form-per-folder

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

#5390: one rule in Ian's manual, directly after the file name rule (#5251).

Four readings the issue leaves open, chosen here: an unknown value or an empty list passes the test, a
field that makes no sense on a note does not; a page in the owner's chapter layer takes the fact in its
prose, because its layout has no infobox; a property another rule or a skill reads by name stays; and a
hub whose schema still declares other partial fields follows it until it drops them, as in #5385.

### CREATE

- [x] Ian's manual: *All notes in a folder share one form*, after *A note's file name shows which folder
  it is in*

### TEST

- [x] Read the rules it touches (#4742, #5082, #5204, #5254, #5314, #5384, #5385) and settled each
  overlap in the text

### DEPLOY: docs/5390-one-form-per-folder

In a markdown vault all notes in a folder now share one form (#5390): the same kind of file name and the
same properties, each of which every note can fill in. A fact that fits only some notes goes in an info
table in the text, and a value that changes or is sorted on goes in a list page that links to the note.
Different kinds of notes may share a folder, told apart by one `Kind` property with a view per kind.
Fields a rule or a skill reads by name stay, and a hub's schema is followed until the hub changes it.

**Score:** 2

#### What makes this deploy extra special

A hub's folders get a short property panel that reads the same on every note, and Ian no longer adds a
property that stays empty on most of them. An existing hub changes nothing until it edits its schema.

**Score:** 2

#### Pull Request

All notes in a folder share one form, with properties every note can fill in
