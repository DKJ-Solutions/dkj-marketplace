## feat/5229-vault-check-folder-note-class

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

Issue #5229: since #5216 Ian's manual says a new folder note carries `folder-note` in its
`cssclasses`, and nothing checked it. Add an opt-in check to `vault-check` (`check-links.ps1`), so a
hub that does not use the class is not flooded.

### CREATE

- [x] `check-links.ps1`: new `-FolderNoteClass <class>` parameter (empty = off). With it, every folder
      note in the vault (`<folder>/<folder>.md`, dot-folders never walked) whose `cssclasses` lacks the
      class is reported as `folder-note-class-missing: <path>`; `cssclasses` is read inline (`x`,
      `[x, y]`) or as a list below the key, the class compared case-insensitively. The summary line
      counts folder notes and the ones without the class.
- [x] `SKILL.md`: the parameter and the finding documented.
- [x] `vault-check.tests.ps1`: six asserts -- off by default; inline, bracketed, quoted mixed-case and
      list forms pass; no frontmatter, a list without the class and the value in another property are
      named; a row and a dot-folder are no folder notes; the summary; nothing written.

### TEST

- [x] `vault-check.tests.ps1` run alone: 55 passed, 0 failed. The full gate is `ship-pr`'s.

### DEPLOY: feat/5229-vault-check-folder-note-class

`vault-check` can now report a folder note that lacks the hub's `folder-note` class (#5229), the
rule Ian's manual gained in #5216: pass `-FolderNoteClass folder-note` and every folder note whose
`cssclasses` does not hold it is named as `folder-note-class-missing: <note>`. Without the parameter
nothing changes. A small, opt-in addition to an existing check.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who hides the property list on folder notes can now find the ones that still show it,
by adding one parameter to the check they already run. Noticed only by someone who goes looking.
**Score:** 2

#### Pull Request

vault-check: report a folder note without the folder-note class

