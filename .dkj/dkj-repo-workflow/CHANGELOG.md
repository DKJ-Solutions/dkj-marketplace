# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: fix/4837-merge-batch-int-overflow · 20261204-133220Z

A sweep could not start while merge-on-green had a batch branch on origin: `claim-issue -Candidates`
read `merge-batch/<run-id>-1` as an issue branch and crashed casting the eleven-digit run id to an Int32.
It now skips a number past Int32, there and in a parking clause's `#`-numbers (#4837).

**Score:** 3

#### What makes this deploy extra special

A sweep in a consumer that takes the batch lap, or one whose park reason cites a Shopify theme id,
stops crashing at step 1.

**Score:** 2

#### Pull Request

claim-issue -Candidates survives a merge-batch/<run-id> branch

Plugins: dkj-repo-workflow

[PR #4838](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4838)

---

