## fix/5343-app-install-check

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

Inbound #5343, verified against the tree: neither `prepare-release` nor `go-live` checks the app's npm
install, so a missing `node_modules` under `Get-ShopifyAppRoot` failed `shopify app deploy` at go-live
step 6, after the promotion merged and the theme was live. One file-based rule, used by both: no
`npm` is ever run. `live-preflight` (dkj-specialists-shopify) is left as is, because go-live's check
already lands before the promotion.

### CREATE

- [x] `Get-GoLiveAppInstallState` in `go-live-rules.ps1`: none / missing / stale (lock newer than npm's install record, or no record) / ok.
- [x] `go-live` refuses a missing or stale install before step 2 (promote), or at `app` on a `-ResumeFrom app`.
- [x] `prepare-release` reports it as an `app dependencies` ATTENTION step marked `BLOCKER:` when the range changes app files.
- [x] One sentence each in the `go-live` and `prepare-release` skill pages.

### TEST

- [x] `bwj-go-live.tests.ps1`: the four states with temp directories, the message content, and the wiring in both scripts. 89 pass, 0 fail.
- [x] All three changed `.ps1` files parse cleanly.

### DEPLOY: fix/5343-app-install-check

Inside this repo the change is one rule in `go-live-rules.ps1`, two call sites and their tests.

**Score:** 2

#### What makes this deploy extra special

A store with a Shopify app learns days ahead, from `prepare-release`, that the app's dependencies are not installed. On the day, `go-live -AppDeploy` refuses before the promotion instead of failing `shopify app deploy` with a misleading `@shopify/ui-extensions` version error after the theme is already live. The fix it names is `npm ci` in the app root (#5343).

**Score:** 3

#### Pull Request

prepare-release and go-live check the app's dependencies are installed before the app deploy
