## fix/5472-golive-block-no-cadence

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

`build-golive-block` plans every block for the next Monday, the BWJ stores' release day (#5472). A repo released
on request has none, so its requester is promised a day nobody planned. The no-store seam such a repo already
declares, `Get-ShopifyRepoHasNoStore`, decides it; no new seam.

### CREATE

- [x] `golive-block-rules.ps1`: `-NoReleaseDay` on `Format-GoLiveBlock`, with its Dutch and English texts
- [x] `build-golive-block.ps1`: passes it where the repo declares no store and the caller names no day
- [x] `golive-block` skill page and `WORKFLOW-portable.md`: the new default for a repo without a store
- [x] The two pending blocks on #5457 and #5460 corrected by hand, so their closes do not carry the false day

### TEST

- [x] New asserts: the text in both languages, with and without a version, the refused combinations, and the driver with the seam true, false, and true beside `-ReleaseDay`
- [x] Print-only runs in this repo: no day by default, a day with `-ReleaseDay`, and `-LiveSince` and `-Hotfix` unchanged

### DEPLOY: fix/5472-golive-block-no-cadence

The go-live block no longer promises a release day in a repo that has none. In a repo that declares
`Get-ShopifyRepoHasNoStore`, such as this one, it says the change goes along with the next release and that no
day is planned. Before, it named the BWJ stores' next Monday, so a requester was told a date nobody had set
(#5451). Passing `-ReleaseDay` or `-From` still names a day. A store repo sees no change.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

build-golive-block: a repo without a store is promised no release day

