# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4555-analyses-own-home · 20261129-022821Z

Inside this repo two lifehub playbooks gain one rule each.

**Score:** 1

#### What makes this deploy extra special

In a life hub, the behavioural analyst now delivers each conclusion about the person as **one analysis record** with a status (*open*, then *confirmed*, *revised* or *rejected*, with *replaced by*) and a next-question field, and the placement role files it **beside the dossiers, never in the source library**, its full text once: the dossier links to it and the update is a log line. Prevents what a first live round measured: an analysis table created inside the external-knowledge library, and one conclusion written three times (#4555).

**Score:** 2

#### Pull Request

Analyses about the person: their own home, one full text and a lifecycle

Plugins: dkj-subagents-lifehub

[PR #4558](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4558)

---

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

