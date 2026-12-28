## feat/5483-task-card-thing-property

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

Issue #5483: a life hub split the subject property on a task card in two. The second one is optional and links the page of
the one owned thing a task is about. The plugin had no setting for it: its "second subject property" links the subject
page again, which is something else.

### CREATE

- [x] Ian's manual: the optional thing property (name plus folder), filled only when the task is about that one thing
- [x] `inbox-sync` and `inbox-sweep`: the setting, and the step that fills it on a new card
- [x] `task-phases`: a recurring card's copy carries it over
- [x] `Mine` is gone as the example name of the second subject property. As a folder name it stays (the
  `obsidian-mine-audit` skill, `vault-check` and the naming rule): the issue is about the property.

### TEST

- [x] Text only: every passage names the same setting, and absent it nothing is written. The lint gate checks the links.

### DEPLOY: feat/5483-task-card-thing-property

The life hub team knows a second, optional link on a task card: the one owned thing the task is about, in a property and
folder the hub's Tasks settings name (#5483).

**Score:** 2

#### What makes this deploy extra special

A life hub can name a thing property in its settings, and new and recurring task cards then link the contract, device or app
they are about. It stays empty when there is none, without a report line. Without the setting nothing changes.

**Score:** 3

#### Pull Request

A life hub's task card can link the owned thing it is about in an optional property
