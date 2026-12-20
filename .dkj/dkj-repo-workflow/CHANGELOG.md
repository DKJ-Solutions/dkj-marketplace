# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: feat/retire-publish-to-business · 20261220-145313Z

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

Plugins: dkj-repo-workflow, dkj-specialists-developers

[PR #5342](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5342)

---

