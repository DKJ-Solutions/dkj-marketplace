# Changelog

## [Unreleased]

**1 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4841-owner-words-in-owner-area · 20261204-153504Z

Ian now names everything in the owner's own area (folders, databases, properties) in the words the
owner uses for their own life, not in system terms: before he places one, he asks whether the owner
would use that word for it, and a system term he finds there is proposed for a rename through
`vault-move`. Settings and the schema fields a skill reads keep their own words. The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4841).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian names the owner's area in the owner's own words

Plugins: dkj-specialists-lifehub

[PR #4843](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4843)

---

### DEPLOY: feat/4839-task-card-beside-dossier · 20261204-144018Z

A life hub can now keep each task card beside the dossier it belongs to, instead of in an area or
year subfolder of the Tasks folder. The hub declares the placement in its settings (the dossier
relation, the dossier store, and the done property that marks a card wherever it sits). From then on
`inbox-sync` and `task-phases` write a new card next to its first dossier, every task skill also finds
cards that sit there, dossier readers skip them, and `tasks-to-dossier` links a finished card at its
actual path. A hub that declares nothing works as before. The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4839).

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

dkj-specialists-lifehub: a task card can live next to its dossier

Plugins: dkj-specialists-lifehub

[PR #4840](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4840)

---

### DEPLOY: fix/4837-merge-batch-int-overflow · 20261204-133220Z

A sweep could not start while merge-on-green had a batch branch on origin: `claim-issue -Candidates`
read `merge-batch/<run-id>-1` as an issue branch and crashed casting the eleven-digit run id to an Int32.
It now skips a number past Int32, there and in a parking clause's `#`-numbers (#4837).

**Score:** 3

#### What makes this deploy extra special

A sweep in a consumer that takes the batch lap, or one whose park reason cites a Shopify theme id,
stops crashing at step 1.

**Score:** 2

#### Pull Request

claim-issue -Candidates survives a merge-batch/<run-id> branch

Plugins: dkj-repo-workflow

[PR #4838](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4838)

---

