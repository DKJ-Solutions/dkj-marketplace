## feat/5492-golive-block-app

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

A build robot posts its go-live block as `<slug>[bot]`, which has no association and no repo permission,
so `asana-closed-message` always drops it (#5492). Let a store name one App, and let a person's merge of
the issue's pull request stand in for the write access.

### CREATE

- [x] `scripts/ci/asana-closed-message.ps1` (bwj extension): the optional `Get-GoliveBlockApp` seam, read as text and strictly; `Test-NamedAppComment`; `Read-PersonMergedPull`; both close paths go through the shared trust helper.
- [x] The merged run now logs its trust notes too, so a dropped block says why there as well.
- [x] The plugin README documents the seam; both copies of the workflow say what `pull-requests: read` is for. No new permission.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: 1472 asserts pass, with new cases for the config parse, the App match, who merged, merge-on-green, the reopen boundary and failed reads.
- [x] `closed-message-sessioncheck`, `template-selfcontained` and `no-resolves-hold` pass.
- [x] Reviewed by Victor and Sebastian. Both found that a merge-on-green merge reads as a person's merge (measured on #5490), so a pull request ever labelled `merge-when-green` does not count. Sebastian found that the App could link an old pull request by editing its body, so only the head branch links one.
- [~] Not run against a real App comment on GitHub: no store names an App yet, so the first live run proves that part.

### DEPLOY: feat/5492-golive-block-app

A store can name one GitHub App whose go-live block the closed-message workflow carries, on an issue whose
pull request a person merged.

**Score:** 2

#### What makes this deploy extra special

A store whose build robot works in GitHub Actions can answer `Get-GoliveBlockApp` in
`scripts/repo-config.ps1` with that App's slug. Its go-live block then reaches the requester in Asana, so
nobody has to post it by hand after the merge. It counts only after a person merged the issue's pull
request from a `<prefix>/<n>-...` branch, not through merge-on-green, and every other bot stays untrusted. A store that leaves the function out notices nothing. The
workflow takes the change once its `ref:` line points at this release.

**Score:** 3

#### Pull Request

A store can trust one named GitHub App for the go-live block
