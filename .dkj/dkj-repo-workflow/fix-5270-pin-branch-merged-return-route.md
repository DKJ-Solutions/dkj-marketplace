## fix/5270-pin-branch-merged-return-route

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

#5270: a store checkout left on `fix/asana-scripts-pin-*` after that branch's PR merged was told step
2b's off-trunk route ("on a branch, then ship it through the PR"), and following it pushed the deleted
branch back to origin. The fix recognises that one case and prints the way back instead. The stale-trunk
half is #5269's.

### CREATE

- [x] `update-plugins.ps1` (plugin copy and its root mirror, byte-identical): before the probe, a checkout
  on `fix/asana-scripts-pin-*` asks GitHub for that head's PRs; where one is MERGED, step 2b skips with
  the merged PR's number and `git checkout <trunk>`, then `prune-merged`, and never runs the probe (which
  would judge the branch's own tree). Any other answer, an unanswered one included, falls through
  unchanged. The PR read the #5001 check already made is now one helper, `Get-PinBranchPrs`, shared by both.
- [x] `update-plugins.tests.ps1`: 36b (merged PR: the way back, no ship route, no probe, checkout not
  switched) and 36c (open PR: the ordinary off-trunk line stands).
- [x] `skills/update-plugins/SKILL.md`: step 2b names the case.

### TEST

- [x] `update-plugins.tests.ps1` run once while writing the new scenarios: 278 pass, 0 fail. The full
  gate is left to `ship-pr` and the required CI check.

### DEPLOY: fix/5270-pin-branch-merged-return-route

When `update-plugins` finds a bwj store checkout still on a `fix/asana-scripts-pin-*` branch whose PR has
already merged, step 2b now says so and gives the way back (`git checkout <trunk>`, then `prune-merged`).
Before, it advised shipping the branch through a PR, and following that pushed the merged-and-deleted
branch back to origin.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose update run left a checkout on a merged pin branch is no longer led into
re-pushing that branch.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch whose PR merged gets the return route, not ship-pr

