# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: docs/4886-folder-choice-values-english · 20261207-075052Z

Ian's manual now names the one exception to "choice-list values keep the hub's language": a field
whose values are folders (it decides the subfolder a page lives in) holds English values, for the
whole list, because each value is a container name and the two rules otherwise left a half-migrated
vault ([#4886](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4886)). Renaming such a value
moves the folder and folder note, the field on every page, the schema's choice list, every `.base`
view or filter and every skill layout setting that names it, in one move.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner whose vault splits a folder by a choice field (people by relationship, references by
domain, agenda by recurrence and month) now gets English folder values from Ian, and a rename that
moves everything at once instead of a half-migrated tree.

**Score:** 2

#### Pull Request

Ian's manual: a choice list whose values are folders is English

Plugins: dkj-specialists-lifehub

[PR #4887](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4887)

---

