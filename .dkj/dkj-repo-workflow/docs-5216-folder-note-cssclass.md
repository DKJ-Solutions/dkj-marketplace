## docs/5216-folder-note-cssclass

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

Small-change lane: one manual bullet, no script, skill or guardrail. Inbound #5216 verified: the manual
named no class for folder notes, and the plugin ships no CSS, so the class is the hub's snippet's own.
The issue's optional vault-check finding for a folder note without the class is filed as #5229.

### CREATE

- [x] Ian's manual: a new bullet after the folder-note definition -- a new folder note carries `folder-note` in its `cssclasses`, written in the same write by Ian or any skill that creates one.

### TEST

- [x] Read back: the bullet sits beside the folder-note definition, names no repo or person, and cites #5216.

### DEPLOY: docs/5216-folder-note-cssclass

Ian's manual in [`dkj-specialists-lifehub`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says that **a new folder note carries `folder-note` in its `cssclasses`**, written by Ian or any skill
that creates one, so the hub's CSS snippet can hide the property list there. A folder-notes plugin marks a
folder note only in the file explorer, so without the class in its own frontmatter the note shows the list
again ([#5216](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5216)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's new folder notes open on their content, without a property list at the top.

**Score:** 2

#### Pull Request

Ian's manual: a new folder note carries cssclasses: folder-note

