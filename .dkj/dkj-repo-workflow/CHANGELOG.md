# Changelog

## [Unreleased]

**3 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: feat/claude-code-automation-header · 20261202-082221Z

The header these scripts and skill pages hand to Asana changed in the source; tests and docs follow it.

**Score:** 2

#### What makes this deploy extra special

Every Asana comment the BWJ automations post (the closed, on-hold and reopened messages, the go-live block, `report-issue`'s created comment) now opens with *"— Claude Code automation 🤖"* instead of *"— GitHub automation 🤖"*, so colleagues read who actually writes them. Comments already posted keep the old header.

**Score:** 2

#### Pull Request

Asana comments sign as Claude Code automation instead of GitHub automation

Plugins: dkj-repo-workflow-bwj

[PR #4707](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4707)

---

### DEPLOY: feat/4705-vault-only-settings · 20261202-081133Z

A lifehub consumer can now declare **`settings source: vault only`** in its own facts, and its skills then
read their settings from the vault alone: a missing `Instellingen <skill>.md` stops the skill with one
line instead of falling back to a stale Notion page
([settings-lookup.md](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md),
[#4705](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4705)). Without that fact the Notion
fallback stands.

**Score:** 2

#### What makes this deploy extra special

A repo that moved off Notion can no longer run a skill on archived settings by accident.

**Score:** 2

#### Pull Request

A consumer can declare its vault the only settings source

Plugins: dkj-specialists-lifehub

[PR #4706](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4706)

---

### DEPLOY: feat/4702-vault-lens · 20261202-074815Z

A specialist can now carry a **vault lens** beside its repo lens, for a second place its repo works in
such as an Obsidian vault: `.dkj/dkj-specialists/lenses/specialist-<group>-<id>-vault-lens.md`, read only
in a turn that works in the vault ([README](../../plugins/dkj-specialists/README.md#the-manual-portable-craft--repo-lens),
[#4702](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4702)). It is optional: the roster check
never requires one and never takes it for the repo lens, and an orphaned one is reported like any lens file.

**Score:** 2

#### What makes this deploy extra special

A repo whose specialists also work in a vault gets a place for that vault's knowledge per specialist,
without a new concept and without any cost in a turn outside the vault.

**Score:** 2

#### Pull Request

A vault lens beside the repo lens

Plugins: dkj-repo-workflow, dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-ecomm, dkj-specialists-lifehub, dkj-specialists-shopify

[PR #4704](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4704)

---

