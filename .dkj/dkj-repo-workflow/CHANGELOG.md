# Changelog

## [Unreleased]

**2 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5486-owner-second-account · 20261229-085854Z

The repo facts now name `davekokbwj` as Dave's second account, so a decision or a `Not now` recorded from it counts as
the owner's. A `github-issues-sweep-decisions` pass under `DaveKJohn` ignored such a record and asked again (#5486).

**Score:** 2

#### What makes this deploy extra special

This names an owner account of this repo alone; no subscriber sees it.

**Score:** N/A

#### Pull Request

The repo facts name davekokbwj as Dave's second account

[PR #5487](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5487)

---

### DEPLOY: feat/5483-task-card-thing-property · 20261228-231852Z

The life hub team knows a second, optional link on a task card: the one owned thing the task is about, in a property and
folder the hub's Tasks settings name (#5483).

**Score:** 2

#### What makes this deploy extra special

A life hub can name a thing property in its settings, and new and recurring task cards then link the contract, device or app
they are about. It stays empty when there is none, without a report line. Without the setting nothing changes.

**Score:** 3

#### Pull Request

A life hub's task card can link the owned thing it is about in an optional property

Plugins: dkj-specialists-lifehub

[PR #5485](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5485)

---

### DEPLOY: fix/5482-logbook-hook-order · 20261228-225941Z

The life hub's Logbook Stop hook now settles one question at a time: was the session already sent back, does the reply
report a problem at all, and only then whether a Logbook note covers it (#5482).

**Score:** 2

#### What makes this deploy extra special

In a life hub, a session is no longer sent back to write a Logbook note about a step that is still waiting, and an
existing note that covers the problem is enough. A solution now needs a note of its own.

**Score:** 3

#### Pull Request

Logbook Stop hook decides whether a problem is reported before it asks for a note

Plugins: dkj-specialists-lifehub

[PR #5484](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5484)

---

