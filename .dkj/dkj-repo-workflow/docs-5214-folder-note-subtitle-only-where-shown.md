## docs/5214-folder-note-subtitle-only-where-shown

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

Inbound #5214: narrow the folder-note `Subtitle`/`Summary` rule (#4852) to folder notes something
actually shows. No skill script checks for a `Subtitle` (searched the lifehub plugin's `.ps1` files),
so only the manual changes.

### CREATE

- [x] Ian's manual: a folder note carries `Subtitle` and `Summary` only where a `.base` column or the
  parent page's `##` heading shows them; the "new folder gets its Subtitle" line follows the same
  condition.

### TEST

Doc-only; the gates prove links and structure. Read back: the #4868 rule and the dossier-page rule
(#5065) are untouched.

### DEPLOY: docs/5214-folder-note-subtitle-only-where-shown

Ian's manual: a folder note carries `Subtitle` and `Summary` only where something shows them (#5214),
a column in a `.base` view or the folder's `##` heading on the page above. A folder note nobody's view
reads, such as the task and event folders of a plans area, gets neither, so no Summary goes stale
unseen.

**Score:** 2

#### What makes this deploy extra special

A life hub can drop the two fields from folder notes no view shows, and Ian stops writing them there.

**Score:** 2

#### Pull Request

Ian's manual: a folder note carries Subtitle and Summary only where something shows them

