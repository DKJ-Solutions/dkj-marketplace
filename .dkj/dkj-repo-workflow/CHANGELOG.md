# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: fix/5041-prune-merged-spent-batches · 20261211-103825Z

`prune-merged -IncludeRemote` now hands over the delete line for a spent `merge-batch/*` branch on
the remote instead of keeping it as live work (#5041).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: the CI batch sweep already deletes spent batches, so this only stops a manual
remote triage from misreading the ones it has not reached yet.

**Score:** 1

#### Pull Request

prune-merged recognises spent merge-batch branches

Plugins: dkj-repo-workflow

[PR #5048](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5048)

---

