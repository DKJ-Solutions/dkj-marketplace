# `dkj-specialists-shopify` — the Shopify add-on team

Three specialists for a Shopify store repo, the skills in the table below, and an **operational floor**: the part that is
not advice.

| what | who / where |
|---|---|
| **Liam** 💧 `04-20` | Liquid Developer — features and fixes in the theme code, plus `assets/` and `locales/` |
| **Sandra** 🛍️ `05-21` | Store Manager — read-only admin reconnaissance and the pre-push checklist |
| **Steven** 🗂️ `05-22` | Configuration Manager — theme estate, cleanup policy, CLI and auth reference |
| `start-task` | the skill that opens a task: the branch. The preview theme is no longer part of it — see `push-preview` |
| `push-preview` | the skill that pushes the current branch to its own **unpublished** preview theme, creating that theme on the first push rather than at branch creation |
| `adopt-shopify-floor` | the skill that **places** the floor in your repo: the guard's seams, a starter `.theme-check.yml`, the CI workflow over it, and -- where `Get-ShopifyLiveDeployBranch` is answered -- the scheduled `live-direct-writes` workflow |
| `sync-main` | the **pre-task sync**: mirror the live theme into the trunk without letting live overwrite what the trunk has done since |
| `archive-theme` | the backup that makes removing a spent preview theme recoverable: a verified local copy plus a **committed receipt**. It never removes a theme — see below |
| `theme-lifecycle` | keeps the theme estate from filling up: one verified backup of the live theme with the previous one rotated out, and a dry-run-by-default sweep of the spent preview themes this repo created. Both are keyed on a name prefix this repo wrote, so a theme somebody else created is never in the delete set |
| `live-preflight` | the step between a merged trunk and a live push: it derives the push list from the range, runs the drift check over it, takes one verified backup as the rollback point, and prints the push command. It never runs the push and never writes the authorisation marker |
| `which-theme` | read-only: which theme id and name a storefront URL actually serves, with fingerprints (`-MustContain` / `-MustNotContain`) to tell a cached copy from a fresh one, and the evidence (status, `x-request-id`, UTC time, URL) when a fetch fails. Its `-Path` reads the store's own `Get-StorefrontMarkets` seam (below) ([#4289](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4289)) |
| `check-jsonld` | read-only: validates the JSON-LD structured data of storefront pages, per market and optionally on a preview theme -- every `ld+json` block is parsed, its `@type` named and the fields that tend to go wrong summarised (breadcrumb ids, offers, ratings, FAQ answer text, protocol-relative images). Splits its list arguments on commas itself, because `-File` binds a list as one string, then refuses every target of the wrong shape. Its `-Path` reads the same `Get-StorefrontMarkets` seam as `which-theme` ([#4290](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4290)) |
| `check-sitemap` | read-only: reports the layout of the store's sitemap per domain and market -- the index split by locale and kind, which sitemap holds a URL (`-Find`, `-CsvOut`), URLs in more than one sitemap, the per-kind count difference between the locales of one domain, and with `-Catalog` the products, collections and pages the public JSON lists have that the sitemap lacks (a noindex page is told apart from a real gap; a list cut off at the 25,000 limit is not compared). Markets sharing a domain (`PathPrefix`) share one index, fetched once. Paces itself and retries a rate limit; an incomplete crawl draws no conclusion. Reads the same `Get-StorefrontMarkets` seam ([#4290](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4290)) |
| `measure-buybox` | read-only, runs a local headless Chrome: where the add-to-cart button sits in a product page's buy box, on a REALLY emulated viewport (DevTools `Emulation.setDeviceMetricsOverride`, because resizing a window or framing a page silently measures the wrong width). Reports every block's offset from the top of the box, the box's own place on the page and the sticky ATC bar, so a missed offset is not read as an unreachable button, and says loudly when the measured viewport is not the requested one. The selectors and an optional expectation come from the store's `Get-ShopifyBuyBox` seam (below); with an expectation and the matching width it prints PASS or FAIL and exits 1 on FAIL, otherwise it only measures. Needs node 22 or newer (a hard refusal when absent, never a skip) and Chrome. Its address comes from `-Url` or `-Market`/`-Path` through the `Get-StorefrontMarkets` seam ([#4290](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4290)) |
| `sync-summary` | read-only: makes a live-drift sync readable -- per theme area what was added, changed and removed, then what to look at: removed sections a template still points at, new sections nobody requested, `config/settings_data.json` changes, removed templates. Takes the latest sync commit, `-Commit`, a `-Range` such as `origin/main...origin/live`, or `-SinceTrunk` where the store answers `Get-ShopifyLiveDeployBranch`; `-List` shows recent sync commits. Git only, no network, and it reads the store's own `Get-ShopifySyncReferencePattern` (below) ([#4289](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4289)) |
| `live-direct-writes` | reads git and `gh`, opens at most one issue per run: finds file writes that reached the live deploy branch outside the promotion and the hotfix lane -- a CLI `--allow-live` push or an admin code-editor save, told apart from a theme-editor save by the `Changed by:` line in Shopify's bot commit. Deduped by a marker per commit in issues labelled `live-direct-write`; `-Since` is its floor, `-DryRun` opens nothing. Only for a Git-connected live theme (`Get-ShopifyLiveDeployBranch` answered), where `adopt-shopify-floor` places its scheduled workflow, which fetches the script from the marketplace repo at the release it was placed from ([#4289](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4289)) |
| `shop-admin` | runs one Admin GraphQL query or mutation through `shopify store execute` against the store this repo's own seams name (never an argument), with a session per store so two store repos need no connector switch. A mutation needs `-AllowMutations`; the live-theme guard judges the exact composed call first, so a `themePublish` or a live theme write is refused as a typed one is. On an auth failure it prints the one `shopify store auth` line a person runs, keeping the stored scopes ([#5151](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5151)) |
| `check-shop-connector` | **only for a session without the Shopify CLI** (otherwise `shop-admin`): before the first claude.ai Shopify connector call, confirms the connector is bound to **this** repo's store rather than the one another session switched it to, and on a mismatch names the remedy (`switch-shop`, then `/mcp` to pick the store). It switches itself only where the repo answers `Get-ShopifyConnectorAutoSwitch` with `$true`, the owner's standing approval (#5143); the `/mcp` step stays the person's |
| `carry-theme-translations` | before a person publishes a **different** theme as live (a cutover, a restore), carries the store's per-theme content translations over to the incoming theme through `shop-admin` (the connector only without the CLI) and verifies that none are missing. They live in the store, not in git, so no push or Git connection brings them along |
| `hooks/guard-live-theme.ps1` | **the floor** — a `PreToolUse` guard on the live theme |
| `hooks/shopify-floor-sessioncheck.ps1` | says when that guard is only half armed, when a second one is registered beside it, and when the repo names no store for `check-shop-connector` to compare against |

Teams stack: this one adds to `dkj-specialists-alpha`, and a commercial store typically enables `dkj-specialists-ecomm` beside
it. Which store a repo *is* belongs to that repo's lenses, never to this plugin.

## The floor: why a guard and not a rule

This team exists because a live theme serves real money and Shopify has no locking. The manuals state
that in prose, in three places — and **prose does not stop a command**. Two things make a written rule
insufficient here rather than merely weak:

- **A permission deny list matches a command prefix.** A rule that forbids the CLI never sees the same
  command wrapped in a shell invocation, and a settings file that allows both the CLI and a
  `powershell -Command "…"` wrapper leaves the exact forbidden command reachable by wrapping it. That is
  the default state of a repo, not a misconfiguration.
- **It was built twice.** Two consumers of this plugin independently wrote this same guard before it
  shipped here (inbound [#769](https://github.com/DaveKJohn/claude-code-specialists/issues/769)), and the
  second had to learn the false-positive lesson below from scratch while the first still carries it.

### What it refuses

| | rule | needs configuration? |
|---|---|---|
| 1 | a theme **publish** — always | no |
| 2 | a theme **delete** — always, unless the repo opts into a delete marker; the live theme never | only to opt in |
| 3 | a theme **push** aimed at live — unless authorised, **and** every file it carries is what `origin/<trunk>` holds (#3758, [below](#merged-work-only)) | the id half does; the trunk is `Get-TrunkBranchName`, default `main` |
| 4 | the same three through the Admin API: `shopify store execute` (or `store:execute`) running `themePublish` or a `role: MAIN` (as 1), `themeDelete` (as 2), or another theme write aimed at live, which **no marker authorises** (#3761: its content is inline, so it cannot be held to the trunk the way rule 3 holds a push), read from the command and any `--query-file`/`--variable-file` it names, whether or not `--allow-mutations` is on the line. With no live id configured, every theme write counts as aimed at live; a file it cannot read or place, and a `$(...)`, are refused | the id half does |
| 5 | **every route onto the deploy branch** of a Git-connected live theme (#3014, widened by #4329) — unless authorised with the live-push marker (one marker, no second seam; add `# <marker>` to that exact command). The routes: a **`git push`** whose refspec destination is that branch, `--all`/`--branches`/`--mirror`, a glob or a refspec the shell still expands, or no refspec while that branch is checked out (or while that cannot be told, as after a `cd` or with `git -C` -- so there an explicit refspec or the marker is needed); a **`gh pr create` or `gh pr edit`** whose base (`--base`, `-B`, in any spelling, with or without `refs/heads/`, or a value the shell expands) is that branch, so the promotion PR carries the marker; a **writing `gh api` call** (an explicit POST, PUT, PATCH or DELETE, or the implicit POST of `-f`/`-F`/`--field`/`--raw-field`/`--input`) whose endpoint is `git/refs/heads/<branch>` or `branches/<branch>/...`, or one of whose fields `ref=`, `base=`, `branch=` or `new_name=` names it; and a **local `git commit`, `merge`, `cherry-pick`, `revert`, `am`, `rebase` or `pull`** while that branch is checked out (or while that cannot be told). `gh pr merge` is **not** gated: the PR's base was gated when it was created or edited. On a broken install (no `command-guard-lib.ps1` beside the hook) the target cannot be read, so every `git push` and every `gh pr create|edit` with a base, or `gh api` naming the branch, needs the marker | yes: `Get-ShopifyLiveDeployBranch`; unanswered, the rule does not exist |

Rule 1 has **no escape hatch at all**, and rule 2 has none by default, and that is deliberate:
publishing makes a theme the customer-facing one and a delete cannot be undone, so both stay the store
owner's own keystroke rather than something a marker in a command line can stand in for. The one
exception is opt-in: a repo that answers `Get-ShopifyThemeDeleteMarker` lets a session delete a
preview theme carrying that exact marker, and the live theme stays refused even then
([below](#letting-a-session-clear-away-its-own-spent-preview-themes)).

**Rules 1 to 4 match the CLI's colon form too** (`theme:publish`, `theme:push`, `theme:delete`, `store:execute`): the CLI accepts both spellings, and until #2881 the guard knew only the spaced one.

**Untouched:** every form of `theme pull`, including `--live` — reading is how a pre-task sync works —
pushes to an unpublished preview theme, every `git push` that does not target a configured deploy
branch, and every other command.

### Authorising the deliberate live push

Add the marker to that exact command, as a shell comment:

```bash
shopify theme push --store yours.myshopify.com --theme <live id> --only assets/x.css --allow-live # LIVE-PUSH-AUTHORIZED
```

It is a comment in both shells, so it changes nothing about what runs. **A marker rather than an
environment variable**, because the hook runs as its own process and would not inherit an inline env
prefix — a variable would have to be set session-wide, which is exactly the state that makes a stray push
dangerous. A marker authorises **one** command, visibly, in the transcript.

#### Merged work only

**The marker says somebody meant to push to live. It does not say what** (#3758). So an authorised live
push is also held to the trunk: with `--only`, every named file must hold exactly what `origin/<trunk>`
holds at that path, and a named file this checkout lacks (which the CLI deletes from live) must be absent
there too. Without `--only`, the theme root must be clean and its commit equal to `origin/<trunk>` under
it. A difference in line endings alone is not a difference. Anything else is refused with the files
named. Merge first, fetch, and push what `live-preflight` composes.

It compares **content, not the checked-out branch**: a push from a work branch whose files equal the
trunk's passes, and a push from the trunk with an uncommitted edit does not. What it cannot read, it
refuses: a pattern or a directory in `--only`, a value the shell still expands, a `cd` earlier in the
command, `--environment`, a `SHOPIFY_FLAG_ONLY`/`_PATH`/`_ENVIRONMENT` on the line, or a checkout
without `origin/<trunk>`. It does not reach files git ignores. An Admin API theme write aimed at live
(rule 4) carries its content inline, so nothing could hold it to the trunk: that route is refused outright,
marker or not (#3761). The guard's header names each limit.

## What your repo has to answer

Functions in your own `scripts/repo-config.ps1` — the file `specialists-init` already scaffolds. **Three
belong to the guard**, and one of those is the only one worth answering on day one:

```powershell
function Get-ShopifyLiveThemeId    { return '190793613653' }   # shopify theme list names it
function Get-ShopifyLivePushMarker { return 'SWB-LIVE-PUSH-AUTHORIZED' }
```

| function | absent — or answered non-numerically, which counts as the same thing |
|---|---|
| `Get-ShopifyLiveThemeId` | the **id half of rule 3 cannot fire**: `--allow-live` still blocks, and a push aimed at live *by id* passes. A real hole, so the session check reports it once per session rather than leaving it silent. |
| `Get-ShopifyLivePushMarker` | any marker **ending in** `LIVE-PUSH-AUTHORIZED` is accepted — which is what both existing consumers already write (`SWB-…`, `XOXO-…`). Setting it **narrows** to your spelling alone. |
| `Get-ShopifyThemeDeleteMarker` | **rule 2 stays absolute** — a theme delete is refused and no marker exists that could pass it. That is how the guard behaved before this seam, and an unstated seam has to keep meaning what it meant yesterday. See below. |

The guard reads them on every command, so a change takes effect immediately; nothing needs restarting.

### Letting a session clear away its own spent preview themes

**Opt-in, and off unless you ask for it.** A theme delete is blocked outright by default. A repo whose
preview themes are created and thrown away by the same workflow can hand that cleanup to a session by
naming a marker of its own:

```powershell
function Get-ShopifyThemeDeleteMarker { return 'SWB-THEME-DELETE-AUTHORIZED' }
```

A delete then needs that exact marker on that exact command — the same shape as the live-push
authorisation, and for the same reason: it authorises **one** command, visibly, in the transcript.

```sh
shopify theme delete --store x.myshopify.com --theme 198933086549  # SWB-THEME-DELETE-AUTHORIZED
```

Three things this deliberately does **not** do:

- **The live theme is refused even with the marker.** That check runs *before* the authorisation path, so
  no marker reaches past it. Shopify will not delete a published theme either — this is the belt to that
  braces, and it is the one outcome nothing else in the hook could undo.
- **It does not open deletes generally.** Answering the seam changes nothing about a delete command that
  does not carry the marker.
- **One marker may not do two jobs.** Answer this with the *same* string as `Get-ShopifyLivePushMarker`
  and the delete capability stays **off**. A live-push marker gets written as a matter of routine — it is
  in the step list — so accepting it here would turn every documented live push into standing
  authorisation to delete. It fails safe: the cost of the collision is one word of config, the cost of
  allowing it is a theme.

**Why the default is not simply "allow anything that is not live".** A real Shopify estate is not just the
live theme and this week's preview. It carries dated backups, themes named `DO NOT DELETE`, and abandoned
work from previous agencies — measured on a live store in August 2026: nineteen themes, of which one was
a current preview. Nothing in a command distinguishes a spent preview from any of the rest, so the marker
is what makes the deletion deliberate; being merely non-live is not enough.

### The archive is the other half of that marker, and it does not remove anything

`archive-theme` is the step that makes a removal *recoverable*: it pulls the theme into
`theme-archive/`, verifies the pull landed something that is actually a theme, writes a **committed
receipt** for it, and then **prints** the removal command — with the theme's name and role beside it,
and the marker in place where the seam above is answered — for somebody to run as its own visible act.

**It never runs that command itself, and that is a property of the guard rather than caution.** The
guard is a `PreToolUse` hook: it reads the *command string* of a tool call. A destructive theme command
buried inside a `.ps1` is invisible to it — the tool call reads `powershell -File … -Execute`, which
holds nothing to match. So a script that removed a theme itself would not be a rule broken in the open;
it would be a silent hole in the one mechanism that closes the wrapper vector. One of the two stores
this skill converges had exactly that shape, and closing it is half of what converging bought.

**The receipt is the half that survives the machine.** `theme-archive/` belongs in `.gitignore`, so a
verified archive proves a removal recoverable *on the day it is taken* and nothing keeps that true
afterwards — measured in a store: eight themes archived, all eight gone a week later, the archive
folder absent from the checkout, and the only evidence the 2,934 files had ever existed was one
sentence in a changelog entry. Making the *bytes* durable was rejected (for a spent branch preview the
durable copy is git). What is committed instead is one small text file per theme, naming every file
with its size and SHA-256, and **one event per machine that has held a copy**.

**Two optional seams**, both unanswered by default and both harmless unanswered:

| function | what it decides |
|---|---|
| `Get-ShopifyExternalThemePrefixes` | theme-name prefixes belonging to an outside integration. Matching themes are still archived — a read-only local copy harms nobody — but the printed removal command carries a warning, because removing one breaks that party's integration. |
| `Get-ShopifyArchiveVerifierPath` | a consumer's own receipt verifier, named in the receipt so a reader knows how to check a recovered copy. Unanswered, the receipt says what it can prove without pointing at a tool that is not there. |

**Six more belong to the pre-task sync** (`sync-main`), and only the store is required beside the theme
id — the other five have defaults that are right for both existing Shopify consumers:

| function | default | what it decides |
|---|---|---|
| `Get-ShopifyStoreDomain` | **required** | the store the sync pulls from. It refuses rather than guessing; the skill's `-Store` gets you through one run. |
| `Get-ShopifySyncReferencePattern` | `^[Ss]ync` | the pattern that recognises a sync commit (`sync-summary` reads it too, to find the commits to summarise), matched against the commit **subject** read as its own field — a .NET regex, not git's `--grep`, which the lookup no longer uses. It applies to the repo-wide answer and to each path's own base alike. **Narrow it if your history says so, never widen it:** a base is the *most recent* match, so a looser pattern can only move it forward and protect fewer files. |
| `Get-ShopifySyncBranchPrefix` | `sync/live-` | the drift branch's prefix. Yours to set because it has to line up with whatever your PR guardrails and CI exempt. |
| `Get-ShopifySyncMerges` | `$false` | `$true` opens the PR and merges once CI is green. The default pushes and stops, so somebody *looks* at what third parties changed before it becomes the base of new branches. |
| `Get-ShopifySyncPrBody` | *(none)* | the PR body, given the classified rows and the body the script already composed. Answer it only where the PR body **is** your review policy — a template, a checkbox, a fixed wording. Unanswered, the default already names both halves and every path with its kind. |
| `Get-ShopifySyncPrLabels` | *(none)* | the label(s) the sync PR carries — a string or an array of them. Answer it where a guardrail workflow **fails an unlabelled PR**: without one the sync PR goes red on CI and cannot merge. They go on the `gh pr create` *and* on the line the non-merging path prints, so whichever route you take carries them. |
| `Get-TrunkBranchName` | `main` | the trunk. Not a Shopify seam — the sync simply reads it if your repo has answered it. |

**And two more belong to the preview push** (`push-preview`), which otherwise reuses the store domain,
the live theme id and the trunk from the two tables above:

| function | default | what it decides |
|---|---|---|
| `Get-ShopifyPreviewUrls` | one URL on the store's own domain | the preview URL(s) printed after a push. Answer it in a **multi-market** store to get one per market or locale. |
| `Get-ShopifyThemePrefix` | `dkj-` | the reserved prefix on every theme these scripts create (previews and backups), e.g. `'mystore-'` gives `mystore-main` ([#3952](https://github.com/DKJ-Solutions/dkj-marketplace/issues/3952)). Lowercase letters, digits and hyphens, ending in `-`, at most 25 characters; anything else is refused. `push-preview`, the sweep and the backup all read it, and `dkj-` stays recognised as this repo's after a move, so no existing theme is orphaned or duplicated. See [`theme-lifecycle`](skills/theme-lifecycle/SKILL.md#the-prefix-is-the-stores-own-3952). |

**And one belongs to the storefront checks** (`which-theme`, `check-jsonld` and `check-sitemap`, through one shared reader), which read no other seam:

| function | default | what it decides |
|---|---|---|
| `Get-StorefrontMarkets` | *(none)* | the store's markets, one row each with `Market`, `Domain` (a bare host, no scheme or trailing slash) and optional `PathPrefix` (`''` or e.g. `/de`), as hashtables or objects, in display order. Needed for `-Path` (of either check) and by `check-sitemap`, which has no `-Url` form: the URL is `https://<Domain><PathPrefix><path>`. Unanswered, `-Path` refuses and names `-Url`, which always works; `check-sitemap` refuses and names the seam. Same name and row shape the BWJ extension documents, so a store that answers it once serves both. |

**That one is a seam because the market table genuinely is per-store, and the rest of the job is not.** One
consumer runs a single domain with locale-prefixed paths (`/`, `/en`, `/de`, `/nl-gb`, …); another runs five
separate domains. A shipped table would have produced four domains that do not exist. What *is* shared is
that a preview link needs `_ab=0&_fd=0&_sc=1` to survive the first internal click — without them the
preview holds only through the cookie, and you are then looking at **live** while believing you are looking
at the preview. A consumer lost a whole review to that. The built-in single URL carries them; a seam answer
has to carry them itself.

**And one belongs to `measure-buybox`**, which reads the market table above only for its `-Market`/`-Path` address, and otherwise this seam. The measuring mechanism (the harness, the viewport emulation, the report) is shipped; which elements are the buy box and what the store expects of them is per theme, so it is the store's:

| function | default | what it decides |
|---|---|---|
| `Get-ShopifyBuyBox` | *(none)* | one hashtable. `BoxSelector` (the buy box element) and `AtcSelector` (the add-to-cart button inside it) are required. Optional: `BlockSelectors` (a list of selectors whose offset from the top of the box is reported; the ATC button is always one), `StickySelector` (the sticky add-to-cart bar; unnamed means "not measured"), `MobileMaxWidth` (the largest mobile viewport width in px, default `749`: it decides the mobile emulation and the media query the report names), and an expectation, `AtcMaxTop` (px, at most, from the top of the box) **with** `AtWidth` (the viewport width it applies to), which come as a pair. With an expectation and a measured `innerWidth` equal to `AtWidth` the run prints PASS or FAIL and exits 1 on FAIL; without one, or at another width, it measures and says so. Unanswered, the check refuses and names the seam and this row shape, unless `-BoxSelector` and `-AtcSelector` are passed for a one-off run (each overrides its key). |

**`Get-ShopifyLiveThemeId` is recommended rather than required here**, unlike for `sync-main`, and the
difference is which direction the risk runs. `sync-main` reads *from* live, so not knowing which theme is
live means it cannot work at all. `push-preview` pushes to an *unpublished* theme and wants the live id
only for a belt-and-braces refusal — and the guard hook blocks a live-aimed push whether or not the script
recognised the target. So an unanswered seam costs one of two independent refusals, and the script says so
out loud instead of blocking a preview.

**And one belongs to the live-push preflight** (`live-preflight`), which otherwise reuses the estate
store, the live theme id, the trunk and the sync prefix from the tables above:

| function | default | what it decides |
|---|---|---|
| `Get-ShopifyDriftCheckPath` | `scripts/theme/live-snapshot.ps1` | your own drift check — the script that pulls the files about to be overwritten and refuses on content a third party wrote. Unanswered **and** absent at the default path, the preflight says the push list is unchecked rather than pretending it verified one. |
| `Get-ShopifyLiveDeployBranch` | `''` (the CLI push) | the branch a **Git-connected** live theme deploys from (#2998). Named, the preflight verifies a promotion of the trunk into it instead of printing a push -- see the [`live-preflight`](skills/live-preflight/SKILL.md#the-git-connected-mode-2998-3009) page -- and `sync-main` opens the back-flow PR instead of pulling -- see [`sync-main`](skills/sync-main/SKILL.md#a-git-connected-live-theme-the-back-flow-pr-3010). The live-theme guard then refuses a `git push` to that branch without the live-push marker (rule 5 above). |
| `Get-ShopifyAppRoot` | `''` (no app) | the folder of a **Shopify app** the store repo also ships, e.g. `extensions` (#3174). Its files are on no theme, so no push or promotion carries them. Named, the preflight lists the range's files under it and, on a green run, prints `shopify app deploy --path <folder> --allow-updates` for a person to run. `prepare-release` puts the same command in the release-day runbook. |
| `Get-ShopifyThemeLimit` | `20` | how many themes the store's plan holds (#4388): **20 for Basic, Grow and Advanced, 100 for Shopify Plus** ([Shopify help center](https://help.shopify.com/manual/online-store/themes/adding-themes)). `backup-live-theme`, `live-preflight` and `prepare-release` read it for the theme-slot check, through one helper, `Resolve-ShopifyThemeLimit`: unanswered, or answered with anything but a positive whole number, it is 20. It is compared with every role `shopify theme list` returns; whether development themes count toward the library limit is not verified (Shopify keeps a separate 100-development-theme limit). **A store holding more themes than the limit allows proves the limit is not its own**: the check then neither refuses nor orders a sweep, and warns with this seam's name. |

**It is a bridge rather than a permanent seam**, and that is worth knowing before you answer it.
[#2228](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2228) argued that the preflight needed
no new seam, which holds for every **fact** it reads — what it does not have is the **path** of a script
that is still consumer-side. The same issue names that script as a candidate to move up here; the day it
does, this seam stops having a job.

**The preflight reads no marker at all**, and that absence is deliberate. It prints the push command
**without** the authorisation marker, because green means *the checklist is complete and the push is
allowed to be made* and never *the push is authorised*. A run that held your marker in a variable would
be one edit away from printing the authorised command; not reading it is what makes that impossible
rather than merely forbidden.

Every one of them is read through `Get-Command`, so **this plugin depends on no workflow plugin at all**: a
repo on `dkj-repo-workflow` and a repo on none get identical behaviour. That includes
the branch-name flattening `push-preview` needs — Shopify rejects a theme name containing `/`, so the
branch name is taken from `Get-BranchInfo`'s `SafeName` where the repo has it and falls back to replacing
`/` with `-`, which is the same answer.

**You do not have to place any of that by hand** — the `adopt-shopify-floor` skill writes the block, and
takes the theme id and the store as parameters so both are answered in the same move. It also places the
two items every Shopify consumer of this plugin has otherwise written from scratch: a starter
`.theme-check.yml` and the CI workflow over it.

**A placeholder does not count as an answer, on purpose.** `Get-ShopifyLiveThemeId` returning anything
non-numeric — a `VUL-IN` left in place, most likely — is read by both the guard and the session check as
*unanswered*. A theme id is numeric, and the alternative is worse than an absent function: a stub would
silence the report while leaving the id half exactly as inert as before. That is the shape this README
warns about two sections down — a hole with a comment on it.

**A repo with no store says so — and only then does the session check go quiet.** A repo that enables
this team **without a Shopify store** — the plugin's own source repo, or any repo that turns the team on
purely to check that its manifests, frontmatter and hooks still resolve — has no truthful theme id to
give, and a placeholder reads as forgotten. It answers one function instead:

```powershell
function Get-ShopifyRepoHasNoStore { return $true }
```

The floor session check then stays silent on the half-armed finding and on the store finding, exactly as it does once a store
repo has answered the live id — because this is a deliberate, self-authored **declaration**, not
something the check inferred from the tree (a theme directory, a `shopify.theme.toml`). Everything else
is unchanged: the guard hook still runs, with the id half of rule 3 inert, which costs nothing when
there is no store to push to; every other seam behaves as before; and the duplicate-guard finding stays
independent. **Absent — the ordinary case — still means a store repo**, so no real store is ever
silenced by it.

## The one thing to know before you read a `git status` here

**Every pull from live reports files as modified that nobody modified**, and this team's whole safety
model rests on reading that output. The CLI writes each file with the line endings **live** holds, live
holds both, and git checks out according to `core.autocrlf` — two writers, different habits. Measured on
a real store theme: **37 files** reported as modified with **zero changed lines**.

- **Read the drift after a `git add -A`, never off the raw `git status`.** Staging costs nothing for
  exactly those files and leaves only real content standing.
- **Do not pin `eol=lf` in `.gitattributes`.** It is the obvious fix and it makes this **permanent** —
  the same files come back after every pull, forever, converting the one signal that spots a third
  party's in-flight edit into standing noise. What that file should carry is `* text=auto` plus explicit
  `binary` declarations, and nothing else.

Both halves, with the three measurements behind them, are in
[Steven's manual](manuals/specialist-05-22-manual.md#the-cli-rewrites-line-endings-and-that-is-a-property-of-the-tool).
This is a property of the **CLI**, not of any one store, so any Windows Shopify consumer meets it —
which is exactly why it is here rather than in a repo lens (inbound
[#788](https://github.com/DaveKJohn/claude-code-specialists/issues/788), reported by two consumers
independently, one of which had to invert its own first conclusion).

## Converging off a hand-written guard

Read this if your repo wrote its own live-theme guard **before** this plugin shipped one. Both existing
consumers did, and inbound
[#777](https://github.com/DaveKJohn/claude-code-specialists/issues/777) is what that cost the second of
them.

**A plugin refresh does not replace your file. It registers a second hook beside it.** The plugin's guard
comes in through the plugin's own `hooks/hooks.json`; yours sits in your `.claude/settings.json`. Both are
live, both fire on every command, and they agree on their verdict — so two hooks block the same command
twice and nothing looks broken. What made it invisible in practice is worth knowing: that refresh happened
*inside* one version, so there was no bump to prompt anyone to read a changelog.

The floor session check now says so once per session. The route off it:

**0. Answer `Get-ShopifyLiveThemeId` first, if you have not.** This step is numbered zero because it
comes before the other three, and it is the one that makes the rest safe. The shipped guard's third rule
has two triggers, and only `--allow-live` is self-declaring: a push aimed at live **by id** is
recognised only where the repo has said which id that is. So in a repo that has not answered the seam,
the shipped guard is *not* a superset of a hand-written one that does know the id — the two are
complementary, and converging first would remove the only cover that case has. The floor session check
says which of the two situations you are in.

1. **Remove your own `PreToolUse` entry** from `.claude/settings.json`, and then your own script. The
   plugin's guard needs no registration from you — enabling `dkj-specialists-shopify` is the registration.
2. **Keep your test suite**, pointed at the shipped copy. It is the part of a hand-written guard that
   does not become redundant, and the shipped guard's own suite lives in the source repo where you
   cannot run it against your theme.
3. **Your authorisation marker keeps working.** Any marker *ending in* `LIVE-PUSH-AUTHORIZED` is
   accepted, so `SWB-LIVE-PUSH-AUTHORIZED` and `XOXO-LIVE-PUSH-AUTHORIZED` both pass unconfigured.
   Confirm that before you delete anything; set `Get-ShopifyLivePushMarker` only if you want to narrow
   to your spelling alone.

**Converging is a safety improvement, not housekeeping, ONCE THE SEAM IS ANSWERED** — which is why it is
written down rather than tolerated: the shipped guard matches `Bash|PowerShell` where a hand-written one
typically matches `Bash` only, and it carries the false-positive lesson below that the first hand-written
version had to learn on its own. It is a superset in what it catches.

**That sentence used to carry no condition** (inbound #994, August 27, 2026), and the reason it needed
one is worth keeping: the superset argument is about the **matcher**, and the id trigger is about the
**rules**. A guard can be narrower in the first and wider in the second at the same time, which is
exactly the state an unanswered seam produces. The failure direction is silent — the hook keeps
running, everything keeps working, and only a push naming live by its number starts getting through.

The removal stays **your** keystroke. `adopt-shopify-floor` will not do it: taking a `PreToolUse` entry
out of somebody's settings is a deletion, and a consumer who ends up with *no* guard because a script
was confident is worse off than one running two.

## Mentioning a rule is not performing it

This is the part that decides whether a guard survives contact with a repo, so it is worth reading before
changing the matching.

The first version of this guard, in the consumer that wrote it, matched the forbidden words **anywhere**
in the command string. On its first day it blocked, in order: the heredoc that wrote the rule into that
repo's `CLAUDE.md`, and the `perl` one-liner that later edited the same sentence. Neither would have
touched the store.

> A guard that makes its own rule impossible to write down is a guard somebody eventually switches off,
> which is worse than no guard.

So the matching asks **where** the words sit rather than whether they occur:

- **Heredoc bodies are stripped** — `cat > file <<EOF … EOF` writes data and the body never runs. *Unless*
  an interpreter is consuming it (`bash <<EOF`), in which case the body **is** a script.
- **Here-string bodies are stripped** for the same reason — a PowerShell `@' … '@` body is assigned or
  piped somewhere and nothing in it runs. *Unless* the command also shows an execution vector
  (`Invoke-Expression`, `iex`, `[scriptblock]::Create`, or the `eval`/`xargs`/pipe-into-a-shell forms).
- **Text tools are skipped** — a segment led by `grep`, `sed`, `perl`, `awk`, `cat`, `echo`, `git`,
  `Out-File`, `Set-Content`, `Get-Content`, `Select-String` and friends is handling the words, not
  obeying them. *Unless* the command pipes into an interpreter or uses `eval`/`xargs`/`iex`:
  `echo "…" | bash` really does execute.
- **Everything else is matched per shell segment**, so a real command after a heredoc, after a semicolon,
  or inside a wrapper is still caught.

**Every one of those exemptions has a counter-case in the suite** (`scripts/tests/guard-live-theme.tests.ps1`
in the source repo, 141 asserts), because an exemption without one is a hole with a comment on it.

### The two PowerShell halves arrived late, and the asymmetry was not a decision

Inbound #1032, from a consumer moving a printed `shopify theme delete` command out of a format string into
a function its test suite could assert. The matcher has covered **both** shells since the first day — that
breadth is what closes the wrapper vector — while both exemptions above knew only the POSIX spellings. So
the same file, written by the same session, was permitted through Bash and refused through PowerShell:
whether you were allowed to write this rule down depended on which shell your platform uses, which is not
a security boundary.

Of the two repairs, the here-string stripping is the one that matters. The segment split is on **newlines**,
so an unstripped body turns each of its own lines into a segment — the line that matches is the body line,
and the cmdlet that would have earned it the text-tool exemption sits a segment away. Adding the write
cmdlets alone would not have fixed the reported case.

**And the refusal text was the sharper half of the same defect.** What that consumer met told them to
*"add the marker `# …-THEME-DELETE-AUTHORIZED` to this exact command"* — and on a command that writes a
**file**, following that advice **works**, because the marker is matched over the whole command string. A
reader doing as they were told would mark a non-delete as an authorised delete, which is precisely the
erosion the marker exists to prevent. The quote above says a guard making its own rule impossible to write
down gets switched off; this was the sharper version, a guard that made its own rule *hazardous* to write
down. Every refusal now carries one extra line saying that a marker authorises a **command**, never a file
write, and pointing at an editor instead — and the suite asserts that line is there, because a sentence
nothing asserts is a sentence the next edit removes.

### The two limits, stated rather than hidden

- **A text tool asked to execute** — `perl -e` with a `system()` call, say — is exempted and is not
  caught. A deliberate trade: that vector needs somebody to go out of their way, while the false
  positives it would otherwise cause happen every time a repo documents its own safety rules.
- **The MCP vector is not covered.** This guard holds the CLI reached through the Bash and PowerShell
  tools. A publish issued through a Shopify MCP connector is a different path, held by that server's own
  permission prompt.
