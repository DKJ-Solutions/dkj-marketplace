# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

### DEPLOY: feat/4731-vault-rules-folder-guard · 20261202-194734Z

The lifehub vault writers now refuse any write into the vault's rules folder the consumer names, and report
the refused path in one line instead
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md#the-rules-folder-no-writer-writes-there), #4731).

**Score:** 1 -- it prevents a failure that has not happened yet: a mail or web post imported by an
unattended skill landing in the rules folder, where specialists would read it as a house rule.

#### What makes this deploy extra special

A lifehub user who names a rules folder in their facts gets a guard against injected house rules; one who
names none sees no change.

**Score:** 1

#### Pull Request

Lifehub vault writers refuse the house-rules folder

Plugins: dkj-specialists-lifehub

[PR #4732](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4732)

---

