# Changelog

## [Unreleased]

**1 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: docs/5395-trim-where-this-runs · 20261224-142916Z

The always-on roster page no longer spends a full paragraph on which hooks run where. It keeps one short
pointer to the adoption page and to the system administrator's lens, which already carried the facts. That
lens also named the wrong plugin for `roster-sessioncheck`: it ships with the developers team, not the core
team.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Trim 'Where this actually runs' from the always-on roster page

[PR #5400](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5400)

---

### DEPLOY: fix/remove-move-data-to-onedrive · 20261224-140636Z

The `move-data-to-onedrive` skill is gone. It was the former name of `move-data-to-cloud`, kept as a pointer
for one release after the rename in #4571, and it outstayed that by many. The developers team's plugin
description now says "a synced cloud folder" where it still named OneDrive alone.

**Score:** 1

#### What makes this deploy extra special

Typing `/move-data-to-onedrive` no longer works. Use `/move-data-to-cloud`, which does the same for OneDrive
and for any other synced folder.

**Score:** 2

#### Pull Request

Remove the expired move-data-to-onedrive alias skill

Plugins: dkj-specialists-developers

[PR #5398](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5398)

---

