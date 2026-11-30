# Changelog

## [Unreleased]

**1 / 4 minor entries** <!-- pending-tally -->

### DEPLOY: fix/4639-vault-write-rule-older-skills · 20261130-205047Z

The lifehub skills `agenda-sync`, `agenda`, `inbox-sweep` and `ai-radar` now build a vault file from a
calendar title, a mail or a post under the same confinement and escaping rule as the newer vault skills,
instead of a name check that left drive prefixes, streams and unescaped frontmatter open.

**Score:** 2

#### What makes this deploy extra special

N/A -- the hub's owner sees the same files written; only a hostile title is now kept in one value.

**Score:** N/A

#### Pull Request

Point the older lifehub vault-writing skills at the vault-write rule

Plugins: dkj-specialists-lifehub

[PR #4649](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4649)

---

### DEPLOY: feat/4643-move-seam-repoint-links · 20261130-203740Z

`move-seam.ps1` and `migrate-team-family.ps1` now repoint the relative markdown links a seam move breaks,
which until now each consumer repaired by hand after the migration (#4643). A link from outside the seam
into it gets the new folder; a link from inside it out to a sibling under `.claude/` gets the extra climb
and the `.claude/` segment its new depth needs. Lens-to-lens links, links to the repo root, URLs, anchors,
fenced examples and prose are left byte for byte. A `.claude/settings*.json` or `.gitignore` line that
still names the old folder is reported, not rewritten. The shared logic lives in one helper,
`seam-links.ps1`, beside the two scripts.

**Score:** 3

#### What makes this deploy extra special

A maintainer who still has to move a seam no longer finds dead links after the migration, or a red
integrity gate on links into the old folder. Most consumers have already migrated and repaired theirs by
hand, so the reach is narrow.

**Score:** 2

#### Pull Request

move-seam repoints relative links into and out of the moved seam

Plugins: dkj-specialists-developers

[PR #4648](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4648)

---

### DEPLOY: docs/4618-store-records · 20261130-202337Z

The consumer register names the new `dkj-specialists-*` plugin ids for the two BWJ stores.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A
#### Pull Request

Store records follow the migration to dkj-specialists (#4618 step 4)

[PR #4647](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4647)

---

### DEPLOY: docs/4618-consumer-records · 20261130-193811Z

The consumer register names the new `dkj-specialists-*` plugin ids for the six repos that migrated after
v8.0.0, and the etf-tracker record names the marketplace it actually uses.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A

#### Pull Request

Consumer records follow the migration to dkj-specialists (#4618 step 4)

[PR #4644](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4644)

---

