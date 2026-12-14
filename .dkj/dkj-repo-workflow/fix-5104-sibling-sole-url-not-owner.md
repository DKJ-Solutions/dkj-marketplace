## fix/5104-sibling-sole-url-not-owner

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

Issue #5104: a sibling issue whose body cites the owner issue's Asana task URL in prose resolves by
`sole-url`, so its close posted a false "result message follows" on the owner's task and labelled
itself `result-owed`. Direction (from the park comment): a task found by sole URL that another issue of
the repo carries the `asana-task` marker for is not this issue's, for the close and #5105's linked
event alike.

### CREATE

- [x] `asana-closed-message.ps1`: `Get-ClosedMessageDecision` exposes `Source`; new
      `Get-MarkerOwnerIssueNumbers`, `Get-MarkerOwnerSearchApiArgs`, `Read-MarkerOwnerIssues`
      (one `gh issue list --state all --search <gid>` call); `Invoke-Main` returns without a write when
      a sole-url task has a marker owner elsewhere, and carries on as before when that read fails.
- [x] Help text: "HOW THE TASK IS FOUND" states the rule.

### TEST

- [x] `scripts/tests/dkj-repo-workflow-bwj.tests.ps1`: decision `Source`, the owner finder (other
      issue's marker, self excluded, URL-only not an owner, other gid, empty list), the args builder and
      its refusals. Suite green standalone: 1278 asserts passed. `Invoke-Main`'s gh path stays untested,
      like the other readers in this script.

### DEPLOY: fix/5104-sibling-sole-url-not-owner

A sibling issue that names the owner issue's Asana task only by its URL no longer speaks on that task.
When such an issue closes, reopens or gains its link, `asana-closed-message` first checks whether
another issue of the repo carries the task's `asana-task` marker. If one does, it posts nothing, moves
no card and sets no `result-owed`, so the requester no longer gets a promised result message after the
real one, and the session no longer opens on a false result-owed `[ERROR]` (#5104). If that check
cannot be read, the workflow posts as before. A store takes the fix by moving its scripts pin to this
release.

**Score:** 2

#### What makes this deploy extra special

The requester on a split ticket hears the result once, from the issue that owns their task.

**Score:** 2

#### Pull Request

asana-closed-message: a sibling issue citing the owner's task URL is not the task's owner

