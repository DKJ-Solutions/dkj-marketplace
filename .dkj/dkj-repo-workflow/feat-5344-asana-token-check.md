## feat/5344-asana-token-check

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

Inbound #5344 (and its second occurrence in the comment), verified against the tree: `prepare-release.ps1`
never mentions `ASANA_PAT`, and `notify-live -Post` refuses without it at go-live step 8, after the
release is live and cut. Where the repo answers `Get-AsanaProjectGid`, both scripts now check the token
is present in the environment (presence only, never its value). The prepare-release dot-source line is
the same text as #5347's, so the two branches meet without a conflict.

### CREATE

- [x] `Get-GoLiveAsanaTokenState` in `go-live-rules.ps1`: none (no board) / present / missing.
- [x] `prepare-release` reports an `asana token` step: ready, or ATTENTION marked `BLOCKER:`.
- [x] `go-live` refuses at start, before the promotion, when the run will notify and the token is missing; a resume past the promotion stops before it does anything.
- [x] One sentence each in the `go-live` and `prepare-release` skill pages.

### TEST

- [x] `bwj-go-live.tests.ps1`: none (empty, blank, VUL-IN), present, missing (empty, blank), the message content, that the token is never echoed, and the wiring in both scripts. 92 pass, 0 fail.
- [x] All three changed `.ps1` files parse cleanly.

### DEPLOY: feat/5344-asana-token-check

Inside this repo the change is one rule in `go-live-rules.ps1`, two call sites and their tests.

**Score:** 2

#### What makes this deploy extra special

A store whose releases tell Asana cards learns days ahead, from `prepare-release`, that `ASANA_PAT` is not set, as a `BLOCKER` beside the release-notes login. On the day, `go-live` refuses before the promotion instead of reaching `notify-live` with the release already live and cut and leaving the cards untold (#5344).

**Score:** 3

#### Pull Request

prepare-release and go-live check ASANA_PAT before release day needs it

