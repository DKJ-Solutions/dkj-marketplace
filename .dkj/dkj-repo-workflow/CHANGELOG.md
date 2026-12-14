# Changelog

## [Unreleased]

**0 / 2 patch entries** <!-- pending-tally -->

### DEPLOY: fix/5096-dev-preview-fixture-admin-assert · 20261214-105853Z

`dev-preview-sessionstart.tests.ps1` runs to its end again (#5096). Its fixture had stopped creating the
folder it writes the session-start snapshot into, so the suite ended partway, and the asserts after that
point never ran. Repairing the fixture showed one of them was stale: it looked for Admin's product link as a
`menu-item` card, a form Admin's home page has not used since #3830. It now asserts the table row the page
actually draws. Admin itself did not change.

Tier 1, because it prevents a failure that has not yet reached anyone: a regression in Admin's home page
or the session-start snapshot cards would have passed unseen, because the asserts that guard them were
not running.

**Score:** 1

#### What makes this deploy extra special

A test-only change inside this repo; nothing a consumer runs changes.

**Score:** N/A

#### Pull Request

dev-preview-sessionstart: repair the fixture crash and the Admin assert it hid

[PR #5098](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5098)

---

### DEPLOY: fix/asana-scripts-pin-8-14-0 · 20261214-100659Z

The Asana workflows check the shared scripts out at v8.14.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.14.0

[PR #5092](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5092)

---

