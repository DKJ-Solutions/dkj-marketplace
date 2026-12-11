# Changelog

## [Unreleased]

**2 / 7 minor entries** <!-- pending-tally -->

### DEPLOY: feat/trim-branch-doc-guidance · 20261211-100607Z

The guidance block new-branch writes above every branch document's phases is about half as long. It keeps
only what the author acts on: the step marks, the four-heading shape, when DEPLOY is written and that its
reason goes above the Score line, where relative links resolve from, and who the audience tier's reader is.
The dates, the issue history behind each rule and the pointer to `DEVELOPMENT-portable.md` are gone; the
reasoning stays in the scaffolder's git history and the issues it cites. The block also cites no issue numbers
any more, which the issue-mention scan already read past (#1718).

**Score:** 2

#### What makes this deploy extra special

A session opening a new branch reads a shorter block, so it spends less context on it after the next plugin update.
Nothing changes in how a branch is created, gated or folded, and branch documents already open keep their old
block.

**Score:** 2

#### Pull Request

Trim the branch document's guidance block to the lines the author needs

Plugins: dkj-repo-workflow

[PR #5045](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5045)

---

### DEPLOY: fix/5042-freshness-suite-fixture-git · 20261211-093536Z

`release-freshness-sessioncheck.tests.ps1` now builds its fixtures through the shared
`fixture-git-lib.ps1`. A refused `git` launch under the parallel gate now prints
`[FIXTURE GIT FAILED]` and a fixture summary instead of ending the suite as a failure of the hook
(#5042). Repo-internal: only this repo's test gate reads it.

**Score:** 1

#### What makes this deploy extra special

N/A: the change stays inside this repo's test directory, and no consumer takes it.

**Score:** N/A

#### Pull Request

release-freshness suite reports a refused git launch as a fixture failure

[PR #5044](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5044)

---

### DEPLOY: fix/5040-sweep-spent-merge-batches · 20261211-092334Z

Spent `merge-batch/*` branches are now deleted by a `sweep-batches` job that runs on every merge-on-green
run, instead of only when a batch is being built; they no longer stand on the remote for days.

**Score:** 2

#### What makes this deploy extra special

N/A -- the merge-batch lap runs only in this repo's own workflow; no consumer template carries it.

**Score:** N/A

#### Pull Request

Sweep spent merge-batch branches on every merge-on-green run

Plugins: dkj-repo-workflow

[PR #5043](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5043)

---

### DEPLOY: feat/5036-dossier-audit-skill · 20261210-213801Z

A life hub's dossiers get a periodic editorial review: the new `dossier-audit` skill reads a vault folder
of dossiers as a whole and lists stubs that are really an item of another page, year-split forks,
oversized pages, missing required sections, mixed title patterns and dated or stale statements. Ian
ranks them as proposals; nothing is written until the owner picks.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner can now ask for one pass over a whole folder and get the clean-up list a manual
editorial round took a session to produce.

**Score:** 3

#### Pull Request

A lifehub dossier-audit skill reviews a folder of dossiers as a whole

Plugins: dkj-specialists-lifehub

[PR #5039](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5039)

---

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

