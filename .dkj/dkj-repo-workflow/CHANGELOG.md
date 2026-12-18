# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

