# Changelog

## [Unreleased]

**1 / 7 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4847-vault-structure-names-english · 20261205-150705Z

Ian now names every new property and container in a life hub vault in English, and renames an existing
one when he touches it, together with every settings file, schema file and `.base` filter that reads
it. Story titles, page prose and choice values keep the hub's own language. The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4847).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian: property names and container names in a vault are English

Plugins: dkj-specialists-lifehub

[PR #4850](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4850)

---

### DEPLOY: docs/4846-folder-note-bundles-databases · 20261205-135219Z

In a life hub, Ian now lays out a folder note over subfolders with one heading per subfolder, in the
order the file explorer shows, each embedding that subfolder's table (its own `.base`, or a view of the
database's `.base` filtered to it). The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4846).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian: a folder note that bundles databases gets one heading per database, in explorer order

Plugins: dkj-specialists-lifehub

[PR #4849](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4849)

---

### DEPLOY: docs/4845-dossier-with-children-is-container · 20261205-133424Z

Ian now keeps at most one story title per path in a life hub. A page that has dossiers under it is a
container with a business name, even when it carries a story's colour; a sequel to a story becomes a
new story beside it rather than a child; and under one parent the dossiers are either all containers or
all stories. The rules are in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4845).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian: a dossier with child dossiers is a container; a story never gets a child; content never beside a container

Plugins: dkj-specialists-lifehub

[PR #4848](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4848)

---

### DEPLOY: feat/4842-rules-folder-approved-write · 20261204-155500Z

A life hub's specialist may now edit a file in the vault's rules folder in an interactive session, but
only the exact change the owner was shown and approved in their own words in that session, written by
the session or the owner rather than copied from mail or the web, and nothing beyond the approved lines.
Skills and scheduled tasks are still refused there, as before. This saves the owner pasting rule edits by
hand after, for example, renaming vault folders. The rule is in
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md#the-rules-folder-no-writer-writes-there) (#4842).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

A specialist may write into the rules folder on the owner's in-session approval

Plugins: dkj-specialists-lifehub

[PR #4844](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4844)

---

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

