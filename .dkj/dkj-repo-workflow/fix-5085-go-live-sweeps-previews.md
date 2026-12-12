## fix/5085-go-live-sweeps-previews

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

Inbound #5085, checked before building: `go-live.ps1`'s eight steps never run `sweep-preview-themes`,
while THEME-LIFECYCLE-portable.md's standing approval 2 owes it after the live push. The reporter
measured 50 spent previews on the consumer's store. `sweep-preview-themes -Execute` deletes only
where the repo answers `Get-ShopifyThemeDeleteMarker`, and otherwise prints the delete commands, so
running it from inside go-live keeps the delete guard's bound. Rule 6's confirmation names every act go-live performs, so it names the sweep too.

### CREATE

- [x] `go-live.ps1` and `go-live-rules.ps1`: a ninth step, `sweep`, after `notify`. It runs
  `sweep-preview-themes -Execute` (never `-BeforePush`) and can be resumed with `-ResumeFrom sweep`.
- [x] `guard-live-theme.ps1` rule 6: the ask and the deny text name the sweep.
- [x] The go-live skill page and THEME-LIFECYCLE-portable.md name the step.

### TEST

- [x] `bwj-go-live.tests.ps1` (81 pass): the nine steps, the `sweep` resume line, and a static read
  that the step follows notify, passes `-Execute` and not `-BeforePush`.
  `guard-live-theme-deploy.tests.ps1` (228 pass): the ask names the sweep. The gates run through `ship-pr`.

### DEPLOY: fix/5085-go-live-sweeps-previews

`go-live` now ends by sweeping the store's spent preview themes, the step THEME-LIFECYCLE says a
store owes after every live push. Before, no step of release day ran the sweep, so previews piled up
release after release. A store that answers `Get-ShopifyThemeDeleteMarker` has them deleted. A store
that does not answer it gets the delete commands printed for a person to run. A failed sweep stops
with a `-ResumeFrom sweep` line, after the release is already live, cut and announced. The
confirmation go-live asks for now names the sweep (#5085).

**Score:** 3

#### What makes this deploy extra special

A store owner no longer finds dozens of old preview themes eating into Shopify's theme limit. The
release they approved now cleans up after itself.

**Score:** 3

#### Pull Request

go-live sweeps the spent preview themes as its last step

