# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4733-settings-file-under-skill-name · 20261202-195225Z

A lifehub skill now finds its settings file in the vault under the skill's own name, `<skill>.md`, before
the old `Instellingen <skill>.md` (#4733). The rule lives once, in
[`settings-lookup.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md),
so every lifehub skill takes it at once. The Notion fallback and its title are unchanged.

**Score:** 2

#### What makes this deploy extra special

A consumer can rename its settings pages to the skill's own name, for example `agenda-sync.md`, once it
has taken this version. That fits a page that also carries a scheduled run's state and log. The old names
keep working, so nothing has to be renamed on the day of the update.

**Score:** 2

#### Pull Request

Lifehub skills find their settings file under the skill's own name

Plugins: dkj-specialists-lifehub

[PR #4734](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4734)

---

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

