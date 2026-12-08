# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

