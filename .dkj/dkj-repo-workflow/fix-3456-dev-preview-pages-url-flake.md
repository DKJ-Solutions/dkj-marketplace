## fix/3456-dev-preview-pages-url-flake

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

#3456 recorded the same CI flake three times (October 25, December 7, December 19, 2026), each on a PR that
touches nothing in dev-preview: `an admin that asks gets the pages url only from the server that answers as its own`
got `''`. Cause, read in the code: `Get-GeneralPagesUrl` probes `/whoami` with a 500 ms default
(`plugins/dkj-repo-workflow/apps/admin/lib/general-pages-state.ps1`), and returns `''` on a late answer as on a
wrong one. The server was up -- the raw `/whoami` assert just before it passed each time -- so a slow shard simply
answered after 500 ms. The default is the product card's render budget and stays; the test is what waits too little.

### CREATE

- [x] `scripts/tests/dev-preview-sessionstart.tests.ps1`: both `Get-GeneralPagesUrl` asserts pass `-TimeoutMs 10000`,
  the negative one too, so its `''` proves "another checkout's server" rather than "a late answer".

### TEST

- [x] `dev-preview-sessionstart.tests.ps1` locally: 452 passed, 0 failed.

### DEPLOY: fix/3456-dev-preview-pages-url-flake

Prevents a failure that has happened three times on CI: a docs-only PR going red on the dev-preview suite because
the identity probe in one assert timed out at 500 ms on a slow shard. Only this repo's own test gate is touched.

**Score:** 1

#### What makes this deploy extra special

Nothing reaches the user of the plugins: the change is a test's wait, and the product's probe keeps its 500 ms.

**Score:** N/A

#### Pull Request

The dev-preview identity assert waits for /whoami instead of failing on a slow CI shard
