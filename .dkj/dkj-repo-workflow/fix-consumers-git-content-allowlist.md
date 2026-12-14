## fix/consumers-git-content-allowlist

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

Small-change lane: one allowlist row in a repo-config seam, no script logic touched.

### CREATE

- [x] Name `consumers` in `Get-GitContentAllowlist` (`scripts/repo-config.ps1`) with its reason

### TEST

- [x] `open-pr` gate (lint + suites) runs at the PR

### DEPLOY: fix/consumers-git-content-allowlist

`git-content-sessioncheck` stops asking to move `consumers/` out of git. The folder is the consumer
registry, not data a user keeps: `check-consumers.ps1`, `check-consumer-siblings.ps1`, the consumer
dashboard and `repo-session` act on it, and `consumers.tests.ps1` reads it in CI, so moving it out would
break those gates. It is now named in `Get-GitContentAllowlist` with that reason.

**Score:** 1

#### What makes this deploy extra special

N/A: a session-start notice in this repo only; nothing a consumer installs changes.

**Score:** N/A

#### Pull Request

Keep consumers/ in git: name it in the git-content allowlist

