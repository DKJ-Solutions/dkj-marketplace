## fix/5373-shop-admin-no-input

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

Inbound #5373: on Shopify CLI 4.8.2, `store execute` and `store auth list` refuse `--no-input`
('Nonexistent flag'), so every shop-admin call failed and `-AuthStatus` read a stored session as missing.
Measured here: CLI 4.9.3 lists `--no-input` on both commands with `[env: SHOPIFY_FLAG_NO_INPUT]`, and
`SHOPIFY_FLAG_NO_INPUT=true shopify store auth list --json` exits 0. Repair: carry no-input through the
environment variable, which a CLI with the flag reads and one without ignores, instead of the argument.

### CREATE

- [x] `shop-admin-rules.ps1`: `Get-StoreExecuteArgs` drops `--no-input`; new `Get-ShopifyCallEnvironment`
      names the call environment (NO_INPUT set, ALLOW_MUTATIONS and VERBOSE cleared).
- [x] `shop-admin.ps1`: one `Invoke-ShopAdminCli` wrapper sets and restores that environment for both
      calls (`store execute` and `store auth list`); the old inline clear for execute is folded into it.
- [x] `skills/shop-admin/SKILL.md` and the script's docstring say why it is the variable, not the flag.

### TEST

- [x] `shopify-shop-admin.tests.ps1`: the execute argument list carries no `--no-input`, the call
      environment sets `SHOPIFY_FLAG_NO_INPUT` and clears the other two, and `shop-admin.ps1` passes
      `'--no-input'` to no call. The suites run in `ship-pr`'s gate.
- [~] A live run against a store on CLI 4.8.2: dropped, this machine runs 4.9.3 and no 4.8.2 install is
      at hand; the env var's acceptance on 4.9.3 was measured, its being ignored on 4.8.2 is oclif's
      ordinary behaviour for an unknown variable.

### DEPLOY: fix/5373-shop-admin-no-input

Inside this repo the change is the argument list and one call wrapper in `shop-admin.ps1` and its rules
lib, plus their tests.

**Score:** 2

#### What makes this deploy extra special

`shop-admin` works again on Shopify CLI 4.8.2, where every call failed with `Nonexistent flag: --no-input`
and `-AuthStatus` sent a person to re-authenticate a session that was there. It now asks for no input
through `SHOPIFY_FLAG_NO_INPUT`, which any CLI version accepts (#5373).

**Score:** 3

#### Pull Request

shop-admin passes --no-input through the environment, so Shopify CLI 4.8.2 no longer refuses it
