## feat/5120-secret-scan-base-ref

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

Run the secrets job's pin, scripts, allowlist and .gitleaksignore from origin/main, not the PR tree.

#### Bootstrap

`origin/main`'s `check-secrets.ps1` does not know `-TrustedRoot` until this PR lands, so the CI step
detects that and falls back to the PR's own copy with a `::warning`. The check reads the base ref's
file, which a branch cannot change, so the fallback cannot fire again once this is on `main`.

### CREATE

- [x] `check-secrets.ps1`: `-TrustedRoot` reads `scripts/repo-config.ps1` and `.gitleaksignore` from that tree; a missing directory fails rather than falling back.
- [x] `secret-scan-lib.ps1`: `Invoke-SecretScan -IgnoreRoot` (defaults to `RepoRoot`) feeds `--gitleaks-ignore-path`.
- [x] `ci.yml` `secrets` job: a worktree of `origin/main`, its own `check-secrets.ps1` run `-Strict -TrustedRoot`, with the bootstrap fallback.
- [x] Security review found that a committed `.gitattributes` with `* -diff` hid a planted key from the real gitleaks, locally and in CI (measured). Closed with `--text` in the log-opts.
- [x] Review: the bootstrap probe is anchored to `[string]$TrustedRoot`; the docs say an allowlist entry a branch needs must land on the trunk first.
- [x] Plugin mirrors synced; the open-pr skill's "accidents, not intent" bullet now says what CI closes and what stays with the reviewer.

### TEST

- [x] `secret-scan.tests.ps1`: 78 passed, among them a real-gitleaks case where `* -diff` no longer hides the key, and including a new case where the branch adds an allowlist entry and a `.gitleaksignore`: without `-TrustedRoot` both are read, with it neither is, and the branch is still the tree scanned.
- [x] By hand: a worktree of this branch, its own copy run `-Strict -TrustedRoot <worktree>` with the real gitleaks 8.30.1: `[OK]`, and the source-repo guard accepts a script run from a worktree.

### DEPLOY: feat/5120-secret-scan-base-ref

In this repo's CI, the `secrets` job now runs the trunk's copy of the scan: the gitleaks pin, `check-secrets.ps1`, `secret-scan-lib.ps1`, `Get-SecretScanAllowlist` and `.gitleaksignore` all come from a worktree of `origin/main`. Before this, a branch could loosen its own scan with an allowlist entry or a fingerprint and still pass. `check-secrets.ps1` gains `-TrustedRoot` for this. Everywhere, locally too, the scan now reads `git log -p --text`, because before this a committed `.gitattributes` marking a file `-diff` hid its content from gitleaks. Two things still come from the branch and stay with the reviewer: the workflow file and inline `gitleaks:allow` comments.

**Score:** 2

#### What makes this deploy extra special

A consumer's local gate now sees through a `-diff` attribute, which was a quiet hole in its secret scan. A consumer that wants the same guarantee in its own CI can now pass `-TrustedRoot`, and the open-pr skill describes how.

**Score:** 2

#### Pull Request

CI secret scan reads its trusted half from the base ref

