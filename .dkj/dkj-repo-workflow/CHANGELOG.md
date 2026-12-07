# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4889-quest-assignments-objectives · 20261207-082521Z

Quinn's manual now fixes the vocabulary of a questline at three levels: a **quest** and a **questline**
are one thing (the end goal), made of **assignments** (the steps, one row each, carrying Done when, XP,
Reward, Difficulty, Status and Order), and an assignment in progress has **objectives** (15 to 30 minute
checklist items) ([#4889](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4889)). A quest is
finished when its last assignment is done, with no status field of its own, and moves out of view with
its folder into `_archief/`; finished assignments in a running quest stay visible.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who works a big project with Quinn gets one fixed set of words (quest, assignment,
objective) instead of "quest" for a step and "questline" for the whole, and a finished quest leaves view
instead of crowding the list.

**Score:** 2

#### Pull Request

Quinn: quest = questline, made of assignments with objectives

Plugins: dkj-specialists-lifehub

[PR #4891](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4891)

---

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

