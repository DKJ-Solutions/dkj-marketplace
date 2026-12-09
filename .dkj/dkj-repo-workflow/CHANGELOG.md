# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: fix/4961-identity-per-folder-fix · 20261209-085413Z

The split-identity session check no longer says the claim step writes the wrong account (it has claimed by
the commit identity since #1315), and it no longer offers only machine-wide fixes.

**Score:** 2

#### What makes this deploy extra special

A machine working in two GitHub accounts at once can now end the `git-identity-sessioncheck` error
without breaking the other account's sessions: the report prints a per-repo `GH_CONFIG_DIR` (set in
`.claude/settings.local.json`) for `gh`, and a repo-local `user.name` or a global
`[includeIf "gitdir:<folder>/"]` block for git, instead of `gh auth login` and a global `user.name`.

**Score:** 3

#### Pull Request

git-identity check: per-folder fixes for a machine working in two GitHub accounts

Plugins: dkj-repo-workflow

[PR #4963](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4963)

---

