# Changelog

## [Unreleased]

**2 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5272-robot-send · 20261218-091252Z

A repo-local `robot-send` skill sends an instruction to Claude on the robot machine through the private
queue repo `DKJ-Solutions/robot-queue`, and reads the answer back (#5272). It is a first test round: the
robot reads and reports only, and takes only the owner's own issues.

**Score:** 2

#### What makes this deploy extra special

N/A: the skill is local to this repo and ships in no plugin.

**Score:** N/A

#### Pull Request

robot-send skill: send an instruction to the robot machine

[PR #5273](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5273)

---

### DEPLOY: fix/5270-pin-branch-merged-return-route · 20261218-085822Z

When `update-plugins` finds a bwj store checkout still on a `fix/asana-scripts-pin-*` branch whose PR has
already merged, step 2b now says so and gives the way back (`git checkout <trunk>`, then `prune-merged`).
Before, it advised shipping the branch through a PR, and following that pushed the merged-and-deleted
branch back to origin.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose update run left a checkout on a merged pin branch is no longer led into
re-pushing that branch.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch whose PR merged gets the return route, not ship-pr

Plugins: dkj-repo-workflow

[PR #5271](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5271)

---

### DEPLOY: fix/5267-stuck-case-record-repair · 20261218-083124Z

`update-plugins` reports `[STUCK]` when this checkout's record did not move. If the record's path differs
from the checkout's only in letter case, the repair it prints now works. It switches to the record's own
spelling for the uninstall, restores `.claude/settings.json` (the uninstall empties its
`enabledPlugins`), and then reinstalls from the checkout. Before, it printed an uninstall that the CLI
refused and an install that left two conflicting records.

**Score:** 2

#### What makes this deploy extra special

The `[STUCK]` repair now leaves one current record, not two conflicting ones.

**Score:** 2

#### Pull Request

update-plugins [STUCK] repair for a case-differing record path

Plugins: dkj-repo-workflow

[PR #5268](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5268)

---

