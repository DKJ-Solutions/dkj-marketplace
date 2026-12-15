## fix/5181-intake-resolved-review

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

Already resolved moves the card to the InReview stage and drafts the closing ask; Step 1 reads the subtasks, and an open subtask keeps the ticket from counting as resolved.

The owner chose "move to review" over the issue's "mark complete" (in chat, December 15, 2026), because
`report-issue` already says nothing in this chain completes a task: the requester ticks it off. The
owner added the subtask half in the same session.

### CREATE

- [x] `asana-intake` Step 1 reads the task's subtasks (`get_task` returns them by default).
- [x] Step 4 *Already resolved*: only when every open subtask is resolved too; then the card moves to the
      `InReview` stage through `move-asana-task`, never completed; the draft ends with the closing ask.
- [x] Output names the card's section and open subtasks; "What it never does" names completing a task.

### TEST

- [x] Doc-only change to one skill page; the lint and test gates run at `open-pr`.

### DEPLOY: fix/5181-intake-resolved-review

An intake that finds a ticket already resolved now moves its Asana card to the review section instead of
leaving it untouched, and it reads the task's subtasks, so a parent is never judged done while a subtask
under it is still open ([`asana-intake`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/skills/asana-intake/SKILL.md), #5181).

**Score:** 3

#### What makes this deploy extra special

A colleague's resolved ticket now shows up in the review section on the board, and an open subtask is no
longer skipped. They see it the next time an intake finds work already done.

**Score:** 3

#### Pull Request

asana-intake: an Already resolved ticket moves to review, and subtasks are read

