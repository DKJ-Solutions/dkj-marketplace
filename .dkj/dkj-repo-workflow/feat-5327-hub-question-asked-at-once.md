## feat/5327-hub-question-asked-at-once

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

Inbound #5327 from a life hub: when `obsidian-issues-sweep` parks an issue on the owner's choice while
the owner is in the conversation, it asks the question right away instead of leaving it for
`obsidian-issues-sweep-decisions`. Unattended runs keep parking. The shared `hub-issues-tracker` block is
left alone on purpose: a subagent never sees the conversation, so it cannot ask the owner anything.

### CREATE

- [x] `obsidian-issues-sweep` step 4: an interactive sweep writes the question and label first, then asks every parked question as a menu (decisions-skill steps 2-3), records the answer and carries out the decided issue in the same run; a session filing such an issue does the same
- [x] `obsidian-issues-sweep-decisions`: says that interactive sweeps ask their own questions, so its pile is what was parked unattended, deferred or unanswered

### TEST

- [x] Diff read against the issue's four asks: ask at once in an interactive run, record the dated decision line and drop the label, carry it out in the same run, write the issue first so an unanswered question stays parked, unattended runs unchanged

### DEPLOY: feat/5327-hub-question-asked-at-once

An interactive `obsidian-issues-sweep` now asks the owner every question it parks, as a menu, in the
same turn as its report. It records each answer as the dated decision line, takes the decision label off
and carries out the decided issue in that same run. The question and its label still go into the issue
first, so a *Not now* or an unanswered menu leaves it parked as before. Unattended runs (a Desktop task,
a schedule) keep parking and reporting, and `obsidian-issues-sweep-decisions` now walks only what those
left behind.

**Score:** 3

#### What makes this deploy extra special

The owner no longer has to start a second skill to answer a question asked while they were present.

**Score:** 2

#### Pull Request

lifehub: an interactive obsidian-issues-sweep asks the owner's question at once
