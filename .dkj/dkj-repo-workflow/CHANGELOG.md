# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: fix/5186-hub-decisions-not-now · 20261215-213134Z

`obsidian-issues-sweep-decisions` now writes a dated **Not now** line below a hub issue's question, skips
that issue on the next pass until something moves, and on a second Not-now asks what the issue really
waits on and re-parks it under that label or waits-on link, the hub's half of #5185
([`obsidian-issues-sweep-decisions`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep-decisions/SKILL.md), [#5186](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5186)).

**Score:** 3

#### What makes this deploy extra special

An owner who answers the hub's open questions is no longer asked again about one they already deferred,
and a question deferred twice moves to what it actually waits on.

**Score:** 3

#### Pull Request

obsidian-issues-sweep-decisions records a Not-now and re-parks a repeated one

Plugins: dkj-specialists-lifehub

[PR #5189](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5189)

---

