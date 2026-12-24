## fix/5396-trunk-notice-store-signal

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

Issue #5396. The issue suggested `Get-ShopifyStoreDomain` as the store signal, unverified. That one does not hold:
some stores leave it unanswered on purpose (see the header of `backup-live-theme.ps1`). The existing declaration
`Get-ShopifyRepoHasNoStore` is the signal instead: a store repo never defines it, and this repo already answers it.

### CREATE

- [x] `trunk-notice-hook.ps1` reads `Get-ShopifyRepoHasNoStore` and names `new-branch` where it answers `$true`.
- [x] Four test cases: the seam true, false, absent and throwing.

### TEST

- [x] `trunk-notice-hook.tests.ps1`: 24 pass, 0 fail.
- [x] The hook run against a clone of this repo on `main` names `dkj-repo-workflow:new-branch`.
- [x] Independent code review of the diff.

### DEPLOY: fix/5396-trunk-notice-store-signal

The trunk notice now names `new-branch` in this repo, which enables the BWJ extension for its ticket chapter
alone. It named `start-task`, the store layer, which refuses on a machine without a Shopify CLI.

**Score:** 2

#### What makes this deploy extra special

A repo that enables `dkj-repo-workflow-bwj` without owning a store, and says so with `Get-ShopifyRepoHasNoStore`
in its `scripts/repo-config.ps1`, is now pointed at `dkj-repo-workflow:new-branch` when a prompt starts on the
trunk. Store repos keep `start-task` and need to do nothing.

**Score:** 1

#### Pull Request

The trunk notice names start-task only in a repo that has a store

