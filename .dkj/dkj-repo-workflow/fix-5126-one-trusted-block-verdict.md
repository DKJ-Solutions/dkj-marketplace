## fix/5126-one-trusted-block-verdict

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

`Invoke-MergedClose` (#5122) and the completed close in `Invoke-Main` each built their own permission
table, ran `Select-TrustedCommentBodies` and judged the block against the last reopen. Two copies of one
judgement can drift (#5126). Extract both halves into one helper each and call them from both places.

### CREATE

- [x] `Select-TrustedIssueComments`: the permission reads (failures logged) plus `Select-TrustedCommentBodies`.
- [x] `Get-RoundBlockVerdict`: the verdict against the last reopen; a failed reopen read is logged and answers `unknown`.
- [x] Both close paths call the two helpers; the merged run now also logs a permission or reopen read that failed.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: 9 new asserts (both paths call each helper, no second permission table, the helpers' drop, carry, `none` without a reopen read, `unknown` on a failed reopen read, `not-reopened`). All 1319 asserts pass.

### DEPLOY: fix/5126-one-trusted-block-verdict

The `asana-closed-message` workflow judges a go-live block in one place for both of its closes (#5126). The
close after a `-NoResolves` merge and the closed message share one trust check and one reopen check, so
they can no longer disagree about whether an issue carries this round's block. The merged run now also
logs a repo permission or reopen time it could not read, as the closed message already did.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

One trusted-block judgement for both closes of asana-closed-message
