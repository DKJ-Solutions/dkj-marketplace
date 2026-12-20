## feat/retire-publish-to-business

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

Owner decided the business marketplace is no longer used: remove the dormant publish-to-business.ps1, its suite, Get-BusinessMarketplaceRepo/-Plugins and cut-release Block 3 (follow-up to #5034).

### CREATE

- [x] Remove `scripts/release/publish-to-business.ps1` and its suite, plus their entries in `.claude/settings.json`, `suite-groups.json` and `suite-durations.json`
- [x] Remove `Get-BusinessMarketplaceRepo` and `Get-BusinessMarketplacePlugins` and their comment history from `scripts/repo-config.ps1`; replace their asserts with a tripwire that both stay undefined
- [x] Remove Block 3 from the `cut-release` skill, and the business publication from `RELEASES-portable.md`, `ADOPTION.md` and the teams README; put two provenance comments in the past tense

### TEST

- [x] `repo-config.tests.ps1`: 126 asserts green
- [x] No live reference left outside the release history (grep over `plugins/`, `scripts/`, `.claude/`, the lenses)

### DEPLOY: feat/retire-publish-to-business

The business marketplace is retired outright (owner's decision, December 20, 2026, following #5034, which
had emptied its target and left the rest dormant). `publish-to-business.ps1`, its suite and both seams
are gone, and the `cut-release` checklist no longer has a Block 3. CI loses a 52-second suite.

**Score:** 2

#### What makes this deploy extra special

The `cut-release` checklist a consumer walks loses a block about publishing to a business repo, which no
consumer could use: the script was never shipped in the plugin.

**Score:** 1

#### Pull Request

Retire publish-to-business and its seams

