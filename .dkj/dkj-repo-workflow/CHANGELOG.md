# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: feat/5229-vault-check-folder-note-class · 20261217-090115Z

`vault-check` can now report a folder note that lacks the hub's `folder-note` class (#5229), the
rule Ian's manual gained in #5216: pass `-FolderNoteClass folder-note` and every folder note whose
`cssclasses` does not hold it is named as `folder-note-class-missing: <note>`. Without the parameter
nothing changes. A small, opt-in addition to an existing check.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who hides the property list on folder notes can now find the ones that still show it,
by adding one parameter to the check they already run. Noticed only by someone who goes looking.
**Score:** 2

#### Pull Request

vault-check: report a folder note without the folder-note class

Plugins: dkj-specialists-lifehub

[PR #5232](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5232)

---

