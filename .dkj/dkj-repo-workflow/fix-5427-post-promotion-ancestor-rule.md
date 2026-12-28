## fix/5427-post-promotion-ancestor-rule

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

Inbound #5427. After a promotion, an entry merged into the trunk after the promoted commit read as live
whenever it shared a path with the promoted range, because the live-push record is one line per path.
Option 2 from the issue: classify by ancestry of the promoted commit the record already names.

### CREATE

- [x] `live-record-lib.ps1`: the parsed record carries `Promotion`; `Get-EntryLiveState -AfterPromotion` makes an entry not live, every changed path held (all four copies identical)
- [x] `cut-release.ps1`: each entry's merge commit is checked with `git merge-base --is-ancestor` against the promoted commit and `origin/<deploy branch>`; an unreadable ancestry is unknown, never live; the summary line counts them; the ff-to-origin remedy says the pulled-in entries land under 'Not live yet'
- [x] `notify-live.ps1`: the same rule, so a post-promotion PR's Asana task is not told it is live
- [x] Code review (Victor): no correctness bug; both scripts now refresh `origin/<deploy branch>` before the ancestry check and treat an unresolvable deploy ref alike. A post-promotion entry on no theme path now reads not live too, by design ("whatever its paths")
- [~] `build-release-notes-page`: it reads the cut's documents, not the record, so it follows the cut with no change

### TEST

- [x] `live-record-lib.tests.ps1`: 121 pass, the promotion on the parsed record and the `-AfterPromotion` cases included
- [x] `cut-release-drive.tests.ps1`: 156 pass, with a real-git case of the v3.7.0 shape (two merges on one path, the record promoted between them)
- [x] `dkj-repo-workflow-bwj.tests.ps1` and `cut-release-guardrail.tests.ps1` green

### DEPLOY: fix/5427-post-promotion-ancestor-rule

`cut-release` and `notify-live` now put an entry merged after the promoted commit under 'Not live yet',
even when it changes a theme file the promoted range made live. Before, the per-path live-push record read
such an entry as live, so following the cut's own `git merge --ff-only origin/main` remedy after a promotion
over-reported the release.

**Score:** 2

#### What makes this deploy extra special

In a store that goes live by promotion, a PR merged after go-live no longer shows up as landed in the
release, and its Asana task is no longer told it is live. Fast-forwarding to origin before the cut is now
safe: those entries wait for the next release.

**Score:** 3

#### Pull Request

cut-release and notify-live: an entry merged after the promoted commit is not live, whatever its paths

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-shopify
