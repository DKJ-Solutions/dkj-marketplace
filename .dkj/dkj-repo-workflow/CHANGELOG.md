# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: fix/5382-robot-not-ready-parked-issue · 20261222-082653Z

The robot's round (`bwj-asana-sweep`) now agrees with `asana-intake` on a card that has no issue yet
and is not ready: it files the issue already parked on the requester (the stage map's
`NeedsInfoLabel`), leaves the card in `NeedsInfo`, and posts its question on the card. When the card
comes back with an answer, the round judges readiness again and lifts the label before building
(#5382). Before, the round filed nothing, so the requester's answer had no issue to land on.

**Score:** 2

#### What makes this deploy extra special

A store whose robot round meets a not-ready card now gets a GitHub issue parked on the requester instead
of nothing, the same as an intake run by hand.

**Score:** 2

#### Pull Request

bwj-asana-sweep: a not-ready card with no issue files a parked issue, as asana-intake says

Plugins: dkj-repo-workflow

[PR #5383](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5383)

---

