## fix/5084-golive-post-needs-link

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

Inbound #5084, checked before building: `build-golive-block.ps1` only warned on a missing `-Link`
(the `[WARNING] No -Link given` branch) and `-Post` went on to the comment. The refusal goes in the
argument checks, so it fires before `gh` reads the issue. `branch.<name>.previewTheme` is verified as
the key `push-preview.ps1` remembers the theme id under. Pre-filling `-Link` from it is left out: the
script does not know the store's preview URL shape, and the session that pushed the preview does.

### CREATE

- [x] `build-golive-block.ps1`: `-Post` refuses a go-live or `-Hotfix` block with no `-Link`, unless
  `-LiveSince`, `-NoStorefrontResult`, a non-result form or `-Force` applies. The print and `-OutFile`
  warning now says `-Post` will refuse. The `-Link` and `-Force` help name it.
- [x] The `golive-block` skill's parameter table says the same.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: through `-File`, `-Post` with no `-Link` is refused for a
  go-live and a `-Hotfix` block, a print-only run still exits 0 with the new warning, and the refusal
  comes before the issue read. The six existing `-Post` runs that test other refusals now carry a
  preview `-Link`. Suite green locally; the gates run through `ship-pr`.

### DEPLOY: fix/5084-golive-post-needs-link

`build-golive-block -Post` now refuses a storefront block that is planned for a release and has no
`-Link`. Before, it only warned. The requester then got the live URLs, which show nothing until the
release, and no preview to test on. The refusal names the preview URL as the fix and points at
`branch.<name>.previewTheme`. An already-live block (`-LiveSince`), `-NoStorefrontResult`, the research,
measurement, by-hand and already-fixed forms post as before, and `-Force` is the deliberate valve
(#5084).

**Score:** 3

#### What makes this deploy extra special

A colleague who asked for a storefront change now always gets a page to test before the release,
instead of a message that says where to look and shows nothing yet.

**Score:** 3

#### Pull Request

build-golive-block: -Post refuses a planned storefront block with no -Link

