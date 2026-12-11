## docs/5047-flat-subject-page-no-status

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

Inbound #5047: in a flat, encyclopedia-shaped vault a subject page carries no lifecycle `Status`;
its state comes from its task cards and its outcome. Asks 1 and 2 (Ian's and Quinn's manuals) apply
as written. Ask 3 names wording `tasks-to-dossier` does not carry: the skill never reports running
dossiers without open cards, so there is nothing to reword there.

### CREATE

- [x] Ian's manual, the flat-shape rule: a subject page carries no `Status`; running, waiting, over and
  past are read from tasks, the outcome and the tense.
- [x] Quinn's manual, the flat quest: the owner chooses the story's outcome, and the game fields add
  nothing the outcome and the task list do not show.
- [~] `tasks-to-dossier`: dropped -- the skill reports no running dossier without open cards, so no
  "running" wording exists to reread.

### TEST

- [x] Docs only: ship-pr's integrity and link checks cover it.

### DEPLOY: docs/5047-flat-subject-page-no-status

In a hub that declares the flat shape, Ian no longer writes a lifecycle `Status` on a subject page,
and Quinn's flat quest ends with the owner choosing the outcome: progress is read from the page's task
cards and its outcome (#5047).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

A subject page in a flat vault carries no Status; progress comes from its tasks

