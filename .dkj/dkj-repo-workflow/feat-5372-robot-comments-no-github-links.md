## feat/5372-robot-comments-no-github-links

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

#5372 was filed with a body copied from #5353 (shipped). Its subject is its title, and #5374 records the
owners' decision of December 21, 2026: robot comments on Asana carry no GitHub URLs, because colleagues
get a 404. This branch builds that decided part, the robot's result comment. Whether the workflow's
closed and created forms and the `Tracked on GitHub:` line drop their GitHub links too is not decided,
and is filed as an issue of its own for the owners' decision.

### CREATE

- [x] `Get-AsanaRobotCommentBody` in `asana-task-lib.ps1` refuses a github.com link, naming the preview as the alternative
- [x] `tasks/bwj-asana-sweep.md` step 4: `-Link` is for the preview only, never a pull request or issue
- [x] `asana-comment-text.ps1`'s usage example passes a preview link instead of a PR link

### TEST

- [x] asserts in `dkj-repo-workflow-bwj.tests.ps1`: four GitHub link spellings refused, a look-alike host passed (run by ship-pr's gate)
- [x] smoke run on this machine: a preview link prints, a PR link is refused with the #5372 message

### DEPLOY: feat/5372-robot-comments-no-github-links

The robot's result comment on an Asana card no longer carries a GitHub link (#5372).
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
`-Robot finished` refuses a github.com `-Link`, and
[`bwj-asana-sweep`](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/tasks/bwj-asana-sweep.md)
links only the preview. The colleagues and management who read the card cannot open the store repos, so
a pull request link was a 404 for them.

**Score:** 2

#### What makes this deploy extra special

A colleague reading a robot-built card sees the status line and, where there is one, a preview they can
open. There is no longer a link that opens a GitHub 404 page.

**Score:** 2

#### Pull Request

The robot's Asana result comment carries no GitHub link

