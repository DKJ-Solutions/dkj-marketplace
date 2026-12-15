## feat/5151-shop-admin-via-store-execute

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

A shop-admin skill whose script runs one Admin GraphQL call through shopify store execute against this repo's own store, held to guard-live-theme; carry-theme-translations moves onto it and check-shop-connector is kept only for a session without the CLI.

### CREATE

- [x] `shop-admin` skill and `scripts/task/shop-admin.ps1`: one Admin GraphQL call through `shopify store execute` against this repo's own store (estate seam, then store domain), mutations only with `-AllowMutations`, the composed line judged by `guard-live-theme.ps1` before it runs, `--verbose` never passed, the re-auth line printed on an auth failure with the stored scopes kept
- [x] pure rules in `scripts/lib/shop-admin-rules.ps1`
- [x] `carry-theme-translations` moved onto `shop-admin`; `check-shop-connector` kept only for a session without the CLI; README, the 05-22 manual and subagent def point at the new route

### TEST

- [x] `scripts/tests/shopify-shop-admin.tests.ps1`: 51 asserts, the guard half driven for real through `-DryRun` (publish, live write in the query and in a variable, no live id configured)
- [~] live read against a store: the probe was declined by the session's permission classifier; the CLI arguments follow `shopify store execute --help` (CLI 4.9.4), so the first live call is the remaining check

### DEPLOY: feat/5151-shop-admin-via-store-execute

A Shopify store repo now reaches its own store's Admin API through a new `shop-admin` skill, which runs `shopify store execute` against the store the repo's own config names, instead of through the claude.ai Shopify connector. `shopify store auth` keeps a session per store, so two store repos worked side by side no longer log each other out or wait for a person's `/mcp` switch. A person authenticates once per store per machine: `-AuthCommand -Scopes <list>` prints the line, and the staff permission *Apps and channels > Manage and install apps and channels* is needed on the store. A write needs `-AllowMutations`. The live-theme guard judges every call, so a `themePublish` or a live theme write is refused here, as it is when typed; the connector never met that guard. `carry-theme-translations` now runs on this route, and `check-shop-connector` is kept only for a session without the Shopify CLI.

**Score:** 3

#### What makes this deploy extra special

A session in one store repo can call the Admin API without anyone switching the connector away from the other store, which was the owner's wait each time the two repos alternated.

**Score:** 3

#### Pull Request

Route the BWJ Shopify skills' Admin calls through shopify store execute

