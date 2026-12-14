## fix/5107-live-direct-write-kind-label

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

`live-direct-writes.ps1` opened its issue with `live-direct-write` only, so in a store that also runs
`dkj-repo-workflow-bwj` every report showed up as a missing-kind-label `[ERROR]` at session start (#5107).
Add `bug` at creation, only where the repo already has that label: gh refuses a create naming a label
the repo lacks, and this check creates no label beyond its own.

### CREATE

- [x] `Get-DirectWriteKindLabel` and `Get-DirectWriteCreateLabels` in `live-direct-writes-rules.ps1`
- [x] the script reads the label names once and passes the labels the rule returns to `gh issue create`
- [x] the script header and the `live-direct-writes` skill page name the kind label

### TEST

- [x] `shopify-live-direct-writes.tests.ps1`: the rule with and without a `bug` label, and a real run
  against the stand-in gh that opens the issue with `--label bug` and creates no label; 62 passed

### DEPLOY: fix/5107-live-direct-write-kind-label

The issue a store's scheduled `live-direct-writes` check opens now carries `bug` beside
`live-direct-write` wherever the repo has a `bug` label, so a store that also runs `dkj-repo-workflow-bwj`
no longer opens its next session on a missing-kind-label `[ERROR]` for it and nobody labels it by hand.
A repo without a `bug` label gets its report exactly as before. Measured in one store, where a report
opened on December 11 was reported three days later and labelled by hand.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix itself: one label added at creation, no new behaviour to announce.

**Score:** N/A

#### Pull Request

live-direct-writes opens its issue with a kind label

