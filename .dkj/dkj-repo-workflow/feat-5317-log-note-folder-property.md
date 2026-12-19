## feat/5317-log-note-folder-property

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

Inbound #5317: a consumer hub replaced the log notes' location text with a folder property (a link to
the folder note, first key) in its log stores, task cards and subject pages. The writers read the
store's schema and follow it; without a folder property, #4990 holds unchanged.

### CREATE

- [x] Ian's manual: new rule *Where the schema declares a folder property, it replaces the location property* after #4990, a task-card bullet, and the two #4990 mentions extended (folder notes keep `Parent`, #4860)
- [x] Skills point to the rule: inbox-sweep, inbox-sync, log-mental-block, obsidian-issues-sweep, tasks-to-dossier, agenda, agenda-sync, task-phases

### TEST

- [x] Diff read: every writer of the location property and every task-card writer in the lifehub plugin now names the folder-property alternative; no other plugin touched; `ship-pr` runs the gates

### DEPLOY: feat/5317-log-note-folder-property

A life hub whose store schema declares a folder property now gets it from every writer: a log note, a
moved task and a new or copied task card carry a link to their folder's folder note as their first
property, and no location text where the schema dropped it. A hub without a folder property sees no
change.

**Score:** 2

#### What makes this deploy extra special

A note stops naming its folder twice, once as text and once as a link.

**Score:** 2

#### Pull Request

lifehub: a log note names its folder with a folder link as first property, where the schema declares one

