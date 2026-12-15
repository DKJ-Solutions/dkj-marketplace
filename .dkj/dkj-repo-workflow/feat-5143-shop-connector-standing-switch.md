## feat/5143-shop-connector-standing-switch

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

Inbound #5143 (a standing switch approval) and #5142 (the mismatch message names a `switch-shop`
argument that does not exist, in the wrong order) rewrite the same step-3 branch of
`check-shop-connector`, so they ship together.

### CREATE

- [x] `check-shop-connector` SKILL.md: how a switch works (no argument, revoke then `/mcp` picks the store), the `Get-ShopifyConnectorAutoSwitch` seam read on a mismatch, the auto-switch message and the corrected wait message; the dead `research/` link replaced by #2879/#2880
- [x] Shopify README skills row and the configuration manager's manual name the seam

### TEST

- [x] The seam one-liner run against a fixture `repo-config.ps1`: `True` only for a boolean `$true`; `False` for `"true"`, `1`, an array, `$false`, `$null` and unanswered

### DEPLOY: feat/5143-shop-connector-standing-switch

`check-shop-connector` gets a **standing switch approval**. A store repo whose `scripts/repo-config.ps1`
answers `Get-ShopifyConnectorAutoSwitch` with `$true` lets the session call `switch-shop` itself when the
Shopify connector is bound to the other store, and asks the person only for the `/mcp` re-authentication,
where they pick this repo's store; the session then runs the check again and goes on only on a match.
Unanswered, a mismatch still waits for a yes. The mismatch message now describes the switch correctly:
`switch-shop` takes no store argument and comes **before** `/mcp`, where the store is chosen
([#5143](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5143),
[#5142](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5142)).

Tier 1: the skill text, its README row and the manual change, and the Shopify plugin documents a new
optional seam. No script or gate is touched.
**Score:** 2

#### What makes this deploy extra special

For someone working two Shopify stores side by side, a connector bound to the wrong store no longer
costs a round trip for permission: one line in each store repo's config, and the only thing left on a
mismatch is the `/mcp` login. Unanswered, nothing changes.
**Score:** 3

#### Pull Request

feat: check-shop-connector switches by itself where the repo carries a standing approval
