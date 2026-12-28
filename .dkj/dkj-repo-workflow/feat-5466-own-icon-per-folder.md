## feat/5466-own-icon-per-folder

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

Inbound #5466: a consumer vault's new house rule, every folder has its own icon, none shared and none
generic. It lands in Ian's manual as its own bullet beside the sibling icon rule (#5428), placed clear of
the line PR #5469 rewords so the two do not overlap.

### CREATE

- [x] `specialist-04-03-manual.md`: new rule *Every folder that has an icon has its own*, with the check
  against the Iconize settings file before an icon is set

### TEST

- [x] Read back against the issue: no shared icon anywhere in the vault, no generic icon, the
  `data.json` check first. Doc-only change; the gates run in `ship-pr`.

### DEPLOY: feat/5466-own-icon-per-folder

Every folder in a vault that has an icon now has its own. No two folders share an icon, wherever they
sit, and a generic folder icon is never chosen. Ian checks the Iconize settings file for the icon before
setting it.

**Score:** 2

#### What makes this deploy extra special

Your vault's icons tell folders apart again. Before, a session could give two folders the same generic
icon. Your vault's own rules file can drop its copy of this rule and point to the manual instead.

**Score:** 2

#### Pull Request

Ian: every folder in the vault has its own icon, never one shared or generic

