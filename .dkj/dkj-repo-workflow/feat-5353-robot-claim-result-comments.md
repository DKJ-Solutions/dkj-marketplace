## feat/5353-robot-claim-result-comments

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

Step 2 of #5353 (step 1 was #5358): give `bwj-asana-sweep` the robot's claim and result comments,
built through the one-source header, plus a skip rule that reads both the new lines and the
hand-written tasks' old `ROBOT STARTED` / `ROBOT RESULT`.

### CREATE

- [x] `Get-AsanaRobotCommentBody` in `asana-task-lib.ps1`: the claim line, or the result's one status line plus links; refuses a multi-line status
- [x] `asana-comment-text.ps1 -Robot started|finished` (`-Machine`, `-Status`, `-Link`) composes it under the header
- [x] `tasks/bwj-asana-sweep.md` step 4: claim before each build, result after it, the skip rule, and the message limit widened to these two comments

### TEST

- [x] asserts in `dkj-repo-workflow-bwj.tests.ps1` for the body, the script's two robot forms and every refusal (run by ship-pr's gate)
- [x] smoke run of both robot forms on this machine

### DEPLOY: feat/5353-robot-claim-result-comments

The robot's working round, [`bwj-asana-sweep`](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/tasks/bwj-asana-sweep.md),
now posts its own claim and result comments on each card it builds (#5353, step 2). It composes both with
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
`-Robot started|finished`, under the one header the workflow's other Asana messages use. A run skips a card
whose newest robot comment is a claim, whether that comment is in the new form or the old hand-written
`ROBOT STARTED` / `ROBOT RESULT` form.

**Score:** 3

#### What makes this deploy extra special

On a card the robot builds, management sees `Robot started on <machine>` and then one status line with
the PR or preview link, in the same voice as the workflow's own messages. No second automation voice and
no long result text. The hand-written robot tasks can go once `scheduled-tasks -Apply` has placed the new prompt.

**Score:** 2

#### Pull Request

The robot sweep posts its claim and result comments through the one header

