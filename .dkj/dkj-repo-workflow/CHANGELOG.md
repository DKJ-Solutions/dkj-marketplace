# Changelog

## [Unreleased]

**1 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4938-profile-measured-clause · 20261208-084559Z

The working-profile page no longer calls the `add_repo`-naming preference line unmeasured. It now agrees
with the orchestrator skill: that line was refused three times, and only an in-chat ask from the owner
counts ([#4938](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4938)).

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

working-profile.md: the add_repo-naming preference line is measured, not still to be measured

Plugins: dkj-specialists-alpha

[PR #4940](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4940)

---

### DEPLOY: docs/4937-profile-plugin-prereq · 20261208-082838Z

The working-profile page now says that the claude.ai preference line loading Chris works only once
`dkj-specialists-alpha` is enabled on that account, and gives a fallback sentence to put in the line
itself: attach `DKJ-Solutions/dkj-marketplace` read-only, read and adopt Chris's persona, and say the
specialists are not callable as subagents
([#4937](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4937)).

**Score:** 2

#### What makes this deploy extra special

A chat user whose account lacks the plugin gets a working Chris instead of a preference line naming a
skill that does not exist.

**Score:** 2

#### Pull Request

Working profile: the chat preference line needs dkj-specialists-alpha enabled, and a fallback when it is not

Plugins: dkj-specialists-alpha

[PR #4939](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4939)

---

