## feat/5116-gitleaks-secret-scan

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

Owner's decision on #5116 (December 14, 2026): the gitleaks binary, pinned by version and checksum, fetched
per runner and per machine, no Docker. Baseline measured before building: gitleaks 8.30.1 over this
repo's last 468 commits took 0.4s and found 7 hits, all `asana-client-id` matching Asana task gids in a test
fixture, so the allowlist needs a rule switch, not only paths.

### CREATE

- [x] `scripts/lib/secret-scan-lib.ps1`: the pin (8.30.1, five platform archives with their SHA-256s), the verified per-machine fetch and cache, the merge-base range, the `Get-SecretScanAllowlist` seam turned into a gitleaks config, the scan and the redacted report
- [x] `scripts/lint/check-secrets.ps1`: the gate script; a local run without a verified binary warns, `-Strict` fails
- [x] `Invoke-WorkflowGates` runs it between lint and the suites; `-SkipSecretScan` on open-pr and ship-pr, recorded in the PR body's Gate bypass; `-SeamRoot` / `-TrustedRoot` force the skip, because the scan reads the branch tree's `repo-config.ps1`
- [x] `ci.yml`: a `secrets` job (full-history checkout, `-Strict`) that `lint-en-tests` now needs and compares
- [x] This repo's own allowlist: `asana-client-id` disabled, with its reason
- [x] Registered and mirrored as shared scripts, the seam's contract row, the config blueprint regenerated
- [x] Documented: the open-pr skill (its own section), ship-pr's parameter table, the scripts README, `CONTRIBUTING-portable.md`

### TEST

- [x] `scripts/tests/secret-scan.tests.ps1`, offline by construction with a fake gitleaks: 64 asserts, including the real cached binary refusing a planted AWS key without printing it
- [x] `check-secrets.ps1` against this repo, from 300 commits back and on this branch: clean, after the one allowlist entry
- [x] Lint gate green
- [x] Review: Victor (code), Sebastian (security), Edith (copy) on the diff

### DEPLOY: feat/5116-gitleaks-secret-scan

The PR gate now scans the branch's own commits for secrets, with [gitleaks](https://github.com/gitleaks/gitleaks) pinned at 8.30.1 and accepted only when its release archive matches the SHA-256 written in `secret-scan-lib.ps1`. `open-pr` runs the scan between the lint gate and the suites, and in this repo a `secrets` CI job, run `-Strict`, is now part of the required `lint-en-tests` check. A finding blocks the push and is printed without the secret. A false positive is answered in the repo with a `.gitleaksignore` fingerprint, a `gitleaks:allow` comment or a `Get-SecretScanAllowlist` entry with its reason, and `-SkipSecretScan` is the escape valve, recorded in the PR body (#5116).

**Score:** 3

#### What makes this deploy extra special

Every consumer's `open-pr` now downloads gitleaks once per machine (from GitHub, about 8 MB) and scans the branch before pushing. A branch carrying something gitleaks reads as a secret is stopped until it is rotated, allowlisted or deliberately skipped. Offline, the scan warns and lets the push through. Consumers' own CI is not changed; adding a `-Strict` step there is up to each repo. See the [`open-pr` skill](../../plugins/dkj-repo-workflow/skills/open-pr/SKILL.md#the-secret-scan-a-pinned-gitleaks-over-the-branchs-own-commits).

**Score:** 4

#### Pull Request

a pinned gitleaks secret scan of the branch's own commits in the PR gate
