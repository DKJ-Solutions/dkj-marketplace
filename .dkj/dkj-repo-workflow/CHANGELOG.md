# Changelog

## [Unreleased]

**2 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4962-logbook-created · 20261209-092503Z

Ian's manual and `inbox-sweep` now keep when a logbook entry happened apart from when it was written,
revising #4952.

**Score:** 2

#### What makes this deploy extra special

A life hub's logbook no longer shows a moment that never existed: the time property holds only the
event's own time (or stays empty), and a new created property (`Created` by default) holds when a
session or skill wrote the entry, as `"YYYY-MM-DD HH:mm:ss"`. Add the property to your updates store's
schema to have it filled; entries from before stay empty.

**Score:** 3

#### Pull Request

lifehub: a logbook entry keeps when it happened apart from when it was written

Plugins: dkj-specialists-lifehub

[PR #4965](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4965)

---

### DEPLOY: fix/asana-closed-message-template · 20261209-090821Z

This repo's own `asana-closed-message` workflow was still pinned to `c9fa022`, the pre-v8.0.0 commit #4665 took ahead of a release, and it lacked the `ISSUE_ASSIGNEES` line from #4664. So the Asana task of a closed `bwj` issue got the older message, which credits only the token owner, and the session check reported an `[ERROR]` at every start. It now matches the v8.10.0 template, pinned to that release's commit.

**Score:** 2

#### What makes this deploy extra special

N/A: this is the workflow file of this repo alone, and no consumer takes it.

**Score:** N/A

#### Pull Request

Bring asana-closed-message.yml back to the v8.10.0 template

[PR #4964](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4964)

---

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

