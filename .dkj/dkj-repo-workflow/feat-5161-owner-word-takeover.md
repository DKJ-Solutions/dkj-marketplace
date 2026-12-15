## feat/5161-owner-word-takeover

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

Verified against #2207 and #2394: the marker-less-branch refusal exists so a session stays off somebody's
mid-flight branch. A person explicitly naming the issue, with no marker standing, is the case #5161
measured on #5155. Design: a `-OwnerWord "<who, when>"` qualifier on `-TakeOver`, the same shape as
`-Parked` (#3846) and `-ApprovedBy` (#4344).

### CREATE

- [x] `Get-TakeOverVerdict` takes `-OwnerWord`: on the untagged one-branch path, foreign authors return
  `take-untagged-owner` instead of `foreign-author`; unread authors, several branches, another tag's
  marker and a closed issue refuse as before.
- [x] `claim-issue.ps1 -OwnerWord` (only with `-TakeOver`, never empty); an open PR on the branch is looked
  up, named in the handover comment, and replaces the checkout line with "continue on a new branch".
- [x] The plain-claim refusal says what it saw (no claim stands, a branch from earlier work is on origin)
  and names the `-OwnerWord` route; so does the `foreign-author` refusal.
- [x] Mirrors copied byte-identical; `claim-issue` SKILL and `github-issues-sweep/claiming.md` document it.

### TEST

- [x] `claim-issue.tests.ps1`: 836 passed, 0 failed, with new cases for every verdict path under
  `-OwnerWord`, the handover comment with and without it, and both entry-point refusals.
- [x] `check-plugin-integrity.ps1`: 0 errors.

### DEPLOY: feat/5161-owner-word-takeover

An owner who names an issue can now claim it when a branch for it, written by another account, sits on
origin with no claim marker: `claim-issue.ps1 <n> -Tag -TakeOver -OwnerWord "<who, when>"` resumes it
and records the word in the handover comment. If a pull request is open on that branch, the claim goes
through but the work continues on a new branch. A sweep never passes it on its own choice. The plain
claim's refusal no longer says somebody is working the issue when no claim stands (#5161).

**Score:** 3

#### What makes this deploy extra special

An owner's "take this issue" no longer stalls on a co-owner's or a second account's leftover branch
until its PR merges.

**Score:** 2

#### Pull Request

claim-issue: let an owner who names an issue take over a marker-less branch another account wrote

Plugins: dkj-repo-workflow

