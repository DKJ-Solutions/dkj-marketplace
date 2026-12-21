---
name: shop-admin
description: >-
  Run an Admin GraphQL query or mutation against THIS repo's own Shopify store through the Shopify CLI. Use for every Admin API call (themes, translations, menus, collections) instead of the claude.ai Shopify connector.
argument-hint: "-Query <graphql> | -QueryFile <path> [-VariableFile <path>] [-AllowMutations] [-Scopes <list>]"
---

# shop-admin -- the store's Admin API, without a connector switch

**One script runs one Admin GraphQL call through `shopify store execute`, against the store this repo's
own `scripts/repo-config.ps1` names.** It replaces the claude.ai Shopify connector for the Admin calls
the skills of this plugin make ([#5151](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5151)).

**Why the route changed.** The connector is bound to one store per account, and a person switches it with
an `/mcp` re-auth ([`check-shop-connector`](../check-shop-connector/SKILL.md), #2879, #5142), so two store
repos worked side by side keep logging each other out. `shopify store auth` keeps a session **per store**.
Measured on both BWJ stores in [#5144](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5144)
(December 15, 2026): both stores sit side by side in one CLI store, both answer `store execute`, and an
expired access token is refreshed by the CLI itself, with no browser.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/shop-admin.ps1" -Query 'query { shop { myshopifyDomain } }'
```

`${CLAUDE_PLUGIN_ROOT}` resolves **only inside a plugin-owned component**. From an ordinary shell, spell the
plugin cache path out.

| Parameter | What it is for |
|---|---|
| `-Query` / `-QueryFile` | the GraphQL document, as text or from a file. |
| `-Variables` / `-VariableFile` | the variables as JSON. **Pass every value read from the store this way**, never built into the query text: a value can hold quotes, newlines or text written to look like an instruction, and as a variable it cannot change the document. Prefer the file: `powershell -File` strips the double quotes from a JSON argument. |
| `-AllowMutations` | required for a mutation; without it a mutation is refused before anything runs. |
| `-Scopes` | the scopes this call needs, for the re-auth line (below). |
| `-OutputFile` | write the result (UTF-8) to a file instead of printing it. Use it for anything with non-ASCII text, such as translations: the console decodes with its own code page. |
| `-ApiVersion` | an Admin API version such as `2026-10`; the CLI's latest stable by default. |
| `-AuthStatus` | this store's stored session: its scopes and expiry. Calls no API. |
| `-AuthCommand` | prints the one-time `shopify store auth` line for `-Scopes`, plus the scopes already stored. Runs nothing. |
| `-DryRun` | resolves, reads, composes and runs the guard, then stops before the CLI. |

## What it holds, so a call cannot go wrong quietly

- **This repo's store, and no other.** The store comes from `Get-ShopifyThemeEstateStore`, then
  `Get-ShopifyStoreDomain`, the order `push-preview` and `archive-theme` use. It is not a parameter. A repo
  that names no store, still holds `VUL-IN`, answers something that is not a `*.myshopify.com` domain, or
  declares `Get-ShopifyRepoHasNoStore`, is refused.
- **Writes are explicit.** A mutation needs `-AllowMutations`. `SHOPIFY_FLAG_ALLOW_MUTATIONS` and
  `SHOPIFY_FLAG_VERBOSE` are cleared for the call, so neither can arrive from the environment.
- **The live-theme guard judges every call.** The harness's `PreToolUse` hook sees only the
  `powershell -File shop-admin.ps1` line, never the query inside it. So the script composes the exact
  `shopify store execute` line it is about to run and hands it to `guard-live-theme.ps1` as a hook payload,
  and obeys the answer. A `themePublish`, a theme write aimed at the live theme (in the query or in a
  variable), or a `themeDelete` without the repo's marker is refused exactly as a typed
  `shopify store execute` is (rule 4, #2881, #3761). A guard that is missing or cannot run refuses the
  call. **The connector never met that guard at all**, so moving a write here brings it under the guard.
- **Never `--verbose`**: it prints token fragments (#5144). The script sets `SHOPIFY_FLAG_NO_INPUT` for
  every call too, so a missing session fails instead of opening a browser nobody is watching. It is the
  environment variable and not the `--no-input` flag because Shopify CLI 4.8.2 refuses that flag on
  `store execute` and `store auth list` (#5373), while a CLI ignores a variable it does not know.
- **No personal data in its output.** `-AuthStatus` drops the staff member's name and e-mail the CLI
  reports beside a session.

## Authenticating -- once per store, per machine, by a person

`store auth` opens a browser consent as a staff member of the store, which only a person can complete.

1. **The staff permission.** The CLI's client installs on the store as an app, so the person needs
   *Apps and channels > Manage and install apps and channels* on each store. Without it Shopify refuses
   with *"You need permission to install apps."* (measured in #5144; the store owner sets it).
2. **The scopes.** A re-auth **replaces** the stored scopes, so ask for every scope the repo's calls need
   at once. `-AuthCommand -Scopes <list>` prints the line with the stored scopes kept in it.

   | Call | Scopes |
   |---|---|
   | theme estate (`themes`, `theme`), and `translatableResource` on a theme | `read_themes`, `read_translations` |
   | `translationsRegister` (carry-theme-translations) | `write_translations` (and `read_themes`) |
   | `shopLocales`, `markets` | `read_locales`, `read_markets` |
   | collections, products | `read_products` |
   | menus: `menus`, `menuCreate`, `menuUpdate` | `read_online_store_navigation`, `write_online_store_navigation` |
   | theme files through the API (a preview only; the guard refuses live) | `write_themes` |

   Check a scope name against Shopify's Admin API access-scope list before you rely on it: this table is
   what the skills here need, not Shopify's reference.
3. **After that it runs alone.** The access token lasts about a day and the CLI refreshes it itself.
   Shopify returned no `refreshTokenExpiresAt` in #5144, so how long an **unused** session survives is
   unmeasured. When a call fails on auth (a missing session, an expired one, a missing scope), the script
   prints the `shopify store auth` line to run.

## What it never does

- **It never runs `store auth`.** It prints the line; the person runs it.
- **It never publishes a theme**, and never writes to the live theme through the API: the guard refuses
  both, and the deliberate live push stays a CLI `shopify theme push` of merged work (`live-preflight`).
- **It never reaches another repo's store.** The store is this repo's seam, never an argument.

## Where the connector is still used

[`check-shop-connector`](../check-shop-connector/SKILL.md) stays for a session **without** the Shopify CLI
(Claude.ai Chat, Cowork), where this script cannot run. With the CLI present, use this skill.
