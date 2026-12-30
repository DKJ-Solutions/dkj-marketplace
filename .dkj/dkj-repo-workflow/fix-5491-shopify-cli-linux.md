## fix/5491-shopify-cli-linux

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

The bounded arm of `Invoke-ShopifyCli` starts `powershell.exe -WindowStyle Hidden` and stops it with
`taskkill.exe`, so every bounded read dies off Windows (#5491). Confirmed by reading the code.

### CREATE

- [x] `scripts/lib/shopify-cli-lib.ps1`: a Unix arm that starts `pwsh` through ProcessStartInfo, copies the raw pipes into the capture files and kills the whole tree; the Windows arm is unchanged. Two mirrors rebuilt.
- [x] `scripts/tests/shopify-cli.tests.ps1`: the stub and the PATH separator work on both platforms.
- [x] `.github/workflows/ci.yml`: `shopify-cli` joins the Linux leg, so the Unix arm is run on `ubuntu-latest` before each merge.

### TEST

- [x] `shopify-cli.tests.ps1` passes on Windows PowerShell 5.1: 32 asserts, the timeout and process-tree kill included.
- [~] Not run on Linux locally: this machine has no Linux. The required `linux-runner-path` check runs the same suite there and blocks the merge if it fails. `push-preview` itself was not run against a store.

### DEPLOY: fix/5491-shopify-cli-linux

The bounded Shopify CLI read works under PowerShell 7 on Linux, and its suite now runs on the Linux CI leg.

**Score:** 2

#### What makes this deploy extra special

`push-preview`, and every other script that reads the theme list, no longer stops at that read on a
Linux runner. A store that builds its previews in GitHub Actions on `ubuntu-latest` can call
`push-preview` instead of its own copy of the steps. Nothing changes on Windows.

**Score:** 3

#### Pull Request

push-preview reads the theme list on Linux
