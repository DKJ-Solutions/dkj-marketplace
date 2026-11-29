# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: feat/4554-references-read-depth · 20261129-020339Z

Inside this repo the shared `knowledge-lookup` block and two lifehub playbooks gain a field and a floor.

**Score:** 1

#### What makes this deploy extra special

Every specialist carrying the [`knowledge-lookup`](../../plugins/dkj-subagents/subagent-shared/knowledge-lookup.md) block now records each reference row's **read depth** (full text, abstract, summary or not opened), so a later session can find the rows still waiting to be re-opened. The behavioural analyst marks a mechanism *established* only when at least one linked source is graded moderate or high and was read beyond its abstract; otherwise it is *mixed* at best. Prevents the failure measured in a first live round: a mechanism marked *established* on one low-graded narrative review (#4554).

**Score:** 2

#### Pull Request

References rows: read depth field and an evidence floor for established

Plugins: dkj-subagents-alpha, dkj-subagents-developers, dkj-subagents-lifehub

[PR #4557](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4557)

---

