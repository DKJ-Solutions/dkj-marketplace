# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: docs/5233-subject-page-no-date · 20261217-095254Z

Ian's manual now says a subject page in a life hub carries no date in its name (#5233): no year,
month or period, so "Own server", never "Own server 2026". What happened in a given year goes in the
page's history section, and renaming a dated page onto an existing lemma merges the two, with the old
name kept as an alias. Log and plans notes may still carry a date. Quinn's manual points at the rule.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose subject pages drift into dated names now has the librarian name them by the
subject alone and fold the dated ones into it. Noticed when such a page is next placed or renamed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a page in Subjects carries no date in its name

Plugins: dkj-specialists-lifehub

[PR #5237](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5237)

---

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

