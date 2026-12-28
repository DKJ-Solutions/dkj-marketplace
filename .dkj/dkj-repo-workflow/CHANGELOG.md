# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

