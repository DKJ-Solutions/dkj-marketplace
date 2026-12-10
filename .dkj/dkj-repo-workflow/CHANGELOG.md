# Changelog

## [Unreleased]

**0 / 3 patch entries** <!-- pending-tally -->

### DEPLOY: feat/5034-retire-business-target · 20261210-200847Z

**The business marketplace publication target is retired** (#5034). `Get-BusinessMarketplaceRepo` in
`scripts/repo-config.ps1` now answers `''`, so a cut in this repo no longer offers the `cut-release`
skill's Block 3. Nobody received the plugins through `BWJ-ecommerce/claude-plugins-bwj` any more, and the
session account could not read it. `publish-to-business.ps1`, `Get-BusinessMarketplacePlugins` and their
suites stay as a dormant capability for a target named with `-TargetRepo`; `repo-config.tests.ps1` pins
the empty default so a target does not return by a stray edit.

**Score:** 1

#### What makes this deploy extra special

N/A: this repo's own release step only; consumers have no such target.

**Score:** N/A

#### Pull Request

Retire the business marketplace publication target

[PR #5038](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5038)

---

### DEPLOY: fix/5033-eol-fixture-after-checkout · 20261210-195733Z

This fixes a flaky test that turned the required CI check red on pull requests unrelated to it: the EOL-only
fixture in the `git-porcelain-lib` suite now keeps a modified `crlf.txt` after `git checkout --`, however
slow the runner is (#5033, after #4176's fix fell short). It changes only the fixture and no shipped script,
so it matters inside this repo only.

**Score:** 2

#### What makes this deploy extra special

N/A: it reaches no user of what this repo ships.

**Score:** N/A

#### Pull Request

Make the EOL-only fixture deterministic after git checkout

[PR #5037](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5037)

---

### DEPLOY: fix/asana-scripts-pin-8-12-0 · 20261210-192817Z

The Asana workflows check the shared scripts out at v8.12.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.12.0

[PR #5035](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5035)

---

