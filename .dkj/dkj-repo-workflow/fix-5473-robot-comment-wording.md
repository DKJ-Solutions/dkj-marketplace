## fix/5473-robot-comment-wording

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

Issue #5473 (Maikel): the robot's two Asana comments read like the other automation comments, a short sentence
with the state word in bold and no machine name. Settled while building, as the issue inferred: a shipped run
posts no comment of its own, because the closed message with the go-live block is its ending.

### CREATE

- [x] `Get-AsanaRobotCommentBody` composes `started` and `stopped` plus an escaped reason, plain or html
- [x] `asana-comment-text.ps1 -Html -Robot started|stopped -Reason`; the retired `-Robot finished` explains itself
- [x] Both task prompts: the skip rule reads the new lines, the older ones and the closed message; step 6 has two endings
- [x] `robot-machine` no longer says the card reads `shipped`

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: both forms, the escaping, the GitHub-link refusal, the retired form's
  message, and that both prompts name every first line the script writes
- [x] `check-plugin-integrity.ps1` without findings

### DEPLOY: fix/5473-robot-comment-wording

The Asana robot's comments now read `Robot has started` and `Robot has stopped unexpectedly` with a one-line
reason, the state word in bold and no machine name (#5473). A shipped run posts none of its own: the closed
message is its ending, and the skip rule in both robot prompts counts it as the result. `-Robot finished`,
`-Status`, `-Link` and `-Machine` of `asana-comment-text.ps1` are retired. A robot machine refreshes its placed
task prompts with `scheduled-tasks` after the plugin update.

**Score:** 2

#### What makes this deploy extra special

A colleague reads on their own card that the robot has started, or that it stopped and why, in the same form as
every other automated comment. Whoever runs a robot machine refreshes the placed prompts once after updating.

**Score:** 3

#### Pull Request

fix: the robot's Asana comments read 'Robot has started' and 'Robot has stopped unexpectedly' with a short reason

