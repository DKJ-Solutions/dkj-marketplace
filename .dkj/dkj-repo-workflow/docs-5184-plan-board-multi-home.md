## docs/5184-plan-board-multi-home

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

Decision A on #5184 (davekokbwj, December 15, 2026): a plan-board task whose work goes to development is
also added to the home board by a person, so `report-issue` and `asana-closed-message` treat it as any
card. No new seam. Verified before writing: `Select-PublicRepoTaskVerdict` allows a task whose boards
*contain* the home board, and `report-issue` already writes the link line and the `created:` comment on a
task off this board and names *Add to project* as the person's act.

### CREATE

- [x] `WORKFLOW-portable.md` step 7: a bullet naming the act, why (the public-repo verdict), and its cost.
- [x] `report-issue` SKILL.md: a plan-board task takes the off-board route, never a plain `gh issue create`.

### TEST

Docs only. The lint and test gates run at `open-pr`.

### DEPLOY: docs/5184-plan-board-multi-home

A task on an Asana plan board, such as a project's phase plan, now has a documented route when its work
becomes an issue: a person adds it to the home board as well, and the session files the issue through
`report-issue`, so the link line, the `created:` comment and the closed message reach it
([#5184](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5184)).

**Score:** 2

#### What makes this deploy extra special

Whoever follows a plan-board task in Asana now sees its GitHub issue and its close on that task, once it
is also added to the BUILD board.

**Score:** 2

#### Pull Request

A plan-board task that becomes development work is multi-homed on the BUILD board
