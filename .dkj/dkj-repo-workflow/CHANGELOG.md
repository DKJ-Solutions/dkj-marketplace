# Changelog

## [Unreleased]

**11 / 15 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4700-wordcount-threshold-signal · 20261201-232417Z

`dossier-wordcount` now treats a dossier's split threshold as a signal, not a hard limit: a page over it
is flagged with either a split along a section that is a topic of its own or one line on why it stays
long, and a split sized only to get under the number is never proposed
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/dossier-wordcount/SKILL.md),
[#4700](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4700)). Ian's manual says the same.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner no longer gets split proposals for long dossiers that are fine as they are (a coherent
piece of advice, a finished dossier, a closed log); a hub that carried this rule on its own rules page
can drop it once this release lands.

**Score:** 3

#### Pull Request

dossier-wordcount: the split threshold is a signal, not a hard limit

Plugins: dkj-specialists-lifehub

[PR #4703](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4703)

---

### DEPLOY: feat/4696-obsidian-issues-sweep-decisions · 20261201-224449Z

New in the life hub: `/dkj-specialists-lifehub:obsidian-issues-sweep-decisions` walks the hub's open
issues that wait on an owner's question in one pass, as menus of four, and writes each answer on the
issue as a dated decision line, which the next `obsidian-issues-sweep` carries out
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep-decisions/SKILL.md),
[#4696](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4696)).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner whose sweep ends with every issue waiting on a question can now answer them all in one
sitting instead of opening each issue, and the next sweep acts on the answers.

**Score:** 3

#### Pull Request

Add obsidian-issues-sweep-decisions

Plugins: dkj-specialists-lifehub

[PR #4701](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4701)

---

### DEPLOY: feat/4697-obsidian-issues-sweep-rename · 20261201-222738Z

The life hub's issues sweep is now `/dkj-specialists-lifehub:obsidian-issues-sweep`, named after the
markdown vault the hub's Issues now live in; the Notion path still works under the new name
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep/SKILL.md),
[#4697](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4697)). The old command redirects for
one release, and a settings note still titled `Instellingen notion-issues-sweep` is read for one release
too.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner types a new command name and renames one settings note
(`Instellingen notion-issues-sweep` to `Instellingen obsidian-issues-sweep`) before the release after
this one; until then the old command and the old title both keep working.

**Score:** 3

#### Pull Request

Rename notion-issues-sweep to obsidian-issues-sweep

Plugins: dkj-specialists-lifehub

[PR #4699](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4699)

---

### DEPLOY: fix/4695-issues-sweep-grouping · 20261201-210836Z

`notion-issues-sweep` now files a new vault issue into the Issues store's declared grouping subfolder
(the year of the opened date is the expected one), the way every other vault writer already did since
#4670. The next issue number counts the files in the subfolders too, so a grouped store never hands
out a number twice, and closing an issue does not move its file ([#4695](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4695)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner whose Issues store is grouped no longer gets new issues flat beside the `.base`, nor a
duplicate issue number.

**Score:** 3

#### Pull Request

notion-issues-sweep writes a new issue into the declared grouping

Plugins: dkj-specialists-lifehub

[PR #4698](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4698)

---

### DEPLOY: feat/4693-references-topic-field · 20261201-170305Z

The shared `knowledge-lookup` block ([`knowledge-lookup.md`](../../plugins/dkj-specialists/specialist-shared/knowledge-lookup.md))
now says that where a references store keeps a topic field, every new row gets exactly one value from the
list on the store's rules page, an unknown topic is added there first, and that field is what the folder is
later split on. Ian's manual ([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md))
checks the field when he places a source, and keeps the folder flat until the lookups read subfolders.

**Score:** 2

#### What makes this deploy extra special

A hub that adds a topic field to its references no longer has to state the rule on its own rules page:
every specialist that adds a source follows it from the shared block.

**Score:** 2

#### Pull Request

A new References row gets exactly one topic value, the future subfolder

Plugins: dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-lifehub

[PR #4694](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4694)

---

### DEPLOY: feat/4684-dossier-event-updates · 20261201-155807Z

Ian's manual ([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md))
now states the general dossier rule rather than only its task-card case: every event becomes a dated
Update with its original date, the summary is refreshed in the same step, "last updated" derives from the
newest Update, lasting facts stay in the body, "waiting on something" means waiting on someone else, and a
dossier page shows the past year of Updates.

**Score:** 2

#### What makes this deploy extra special

A hub user no longer has to keep this rule in the hub's own rules folder: every writer of Updates,
`inbox-sweep` included, follows it from the shared manual, and the local copy can shrink to a reference.

**Score:** 3

#### Pull Request

Every dossier event becomes a dated Update; summary and last-updated follow

Plugins: dkj-specialists-lifehub

[PR #4690](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4690)

---

### DEPLOY: feat/4682-todo-sweep-on-hold · 20261201-152115Z

`asana-dave-todo-sweep` now moves a card whose intake says "a decision comes first" to the board's
`On Hold` section instead of `2. In Progress`, and `move-asana-task` can reach a section without a
stage code by name: `-SectionName 'On Hold'` (#4682).

**Score:** 3

#### What makes this deploy extra special

Whoever sweeps their Asana Todo column no longer has to move decision-first cards out of
`2. In Progress` by hand: they land in `On Hold`, where they wait for the answer.

**Score:** 3

#### Pull Request

asana-dave-todo-sweep moves 'a decision comes first' cards to On Hold

Plugins: dkj-repo-workflow-bwj

[PR #4692](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4692)

---

### DEPLOY: docs/4686-split-language-layers · 20261201-145103Z

The repo's language rule now holds only the language rules (8 KB, down from 17.5 KB); the script
encoding rules have their own rule, loaded for `.ps1` files, and the CI ruleset's history moved to
the system administrator's lens (#4686).

**Score:** 2

#### What makes this deploy extra special

N/A -- these are this repo's own rules and lens; nothing a plugin user takes changes.

**Score:** N/A

#### Pull Request

Split language-layers.md: script-encoding rules and ruleset history move out

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #4691](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4691)

---

### DEPLOY: feat/4683-task-card-readiness-order · 20261201-143536Z

Ian's manual now carries the rule a consumer hub kept on its own: a task card is ready once its four
SMART answers and its Deadline are filled, and a board column sorts by earliest deadline first, ready
before not-ready on an equal deadline, and no deadline last. A not-ready card due within 7 days makes
gathering its missing answers that card's top priority (#4683).

**Score:** 2

#### What makes this deploy extra special

A life-hub user whose hub kept this rule locally can trim it to a reference once they take this
release; any other hub's sessions now order and chase cards the same way.

**Score:** 2

#### Pull Request

Ian's manual: a task card's SMART readiness and deadline set its order on the board

Plugins: dkj-specialists-lifehub

[PR #4689](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4689)

---

### DEPLOY: fix/4681-update-plugins-trunk-behind · 20261201-143050Z

`update-plugins -AllCheckouts` now fast-forwards a checkout's trunk to origin before updating it, so a
trunk that still enables renamed plugin ids no longer fails with `not found`. A trunk that cannot be
fast-forwarded is skipped with a line telling you to run `sync-trunk` there first (#4681).

**Score:** 3

#### What makes this deploy extra special

Whoever runs `update-plugins -AllCheckouts` after a release no longer needs a `sync-trunk -AllCheckouts`
first: one command updates every checkout, including those whose trunk was behind.

**Score:** 3

#### Pull Request

update-plugins -AllCheckouts fast-forwards a trunk behind origin before updating

Plugins: dkj-repo-workflow

[PR #4688](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4688)

---

### DEPLOY: fix/4678-djcylow-local-checkout · 20261201-141757Z

The consumer register now finds the djcylow-react checkout on a machine that clones it as
`djcylow`, so `check-consumers` and the retired-install check read it there instead of skipping it
(#4678).

**Score:** 2

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; nothing a user of the plugins takes changes.

**Score:** N/A

#### Pull Request

consumers/djcylow-react.json: add ../../djcylow as a localCheckout candidate

[PR #4685](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4685)

---

### DEPLOY: feat/4679-split-asana-dave-sweeps · 20261201-140128Z

`asana-dave-todo-sweep` no longer builds: it triages the owner's `1. Todo` cards (intake, issue, card to `2. In Progress`) and parks an issue that is not ready at filing. The build moves to a new skill, `asana-dave-inprogress-sweep`, which takes the owner's cards in `2. In Progress` whose issue in the store repo is open, unparked and not held by somebody else, and builds them top to bottom: claimed, branched, then shipped or parked for the owner's eye.

**Score:** 3

#### What makes this deploy extra special

Triage and build are two commands now, so a pass over the whole Todo column is no longer held up by the build of its first ready card.

**Score:** 2

#### Pull Request

Split the Asana sweeps: Todo triages, In Progress builds

Plugins: dkj-repo-workflow-bwj

[PR #4687](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4687)

---

### DEPLOY: feat/4676-retired-install-check · 20261201-133740Z

A step that removes a compatibility layer now has a second source besides the register. [`check-retired-installs.ps1`](../../scripts/sync/check-retired-installs.ps1) reads this machine's `installed_plugins.json` and the settings of every project those records name and every registered checkout. It then lists three things: a project that still **enables** a plugin id the marketplace no longer declares, with or without an install record (`[BLOCKS]`, exit 1), a record that nothing enables (`[STALE]`), and a project with no record under `consumers/` (`[UNREGISTERED]`) (#4676). The removal step is in Sylvester's lens. Measured on one machine, all 23 `dkj-subagents-*` records, across nine project paths, were stale: no project still enabled an old name.

**Score:** 1 -- prevents the next compatibility-layer removal from breaking a consumer the register does not know, as phone-factory broke on v8.1.0.

#### What makes this deploy extra special

A workshop script in this repo; no plugin ships it, so no reader of a release meets it.

**Score:** N/A

#### Pull Request

Check install records before removing a compatibility layer

[PR #4680](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4680)

---

### DEPLOY: fix/4675-register-phone-factory · 20261201-130832Z

`BWJ-Development/phone-factory` now has a record under [`consumers/`](../../consumers/phone-factory.json). It had been a consumer since #2705 without one, so the consumer checks and the release's "every registered consumer has migrated" test could not see it, which is how the v8.1.0 stub removal broke it (#4675). Whether that removal test should also read the install administration is #4676.

**Score:** 1 -- prevents the next compatibility-layer removal from missing this consumer again.

#### What makes this deploy extra special

The register is workshop administration and travels with no plugin, so no reader of a release meets it.

**Score:** N/A

#### Pull Request

Register phone-factory under consumers/

[PR #4677](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4677)

---

### DEPLOY: docs/4673-vault-note-readable-links · 20261201-122008Z

Ian's manual now says how a vault note is named in a reply: by its vault-relative path without `.md`, as a markdown link whose label is that path and whose target is the app's URI, never the bare `obsidian://` URI with its percent-encoded name (#4673). Onyx's manual and the report step of every vault-mode skill (`agenda-sync`, `agenda`, `ai-radar`, `dossier-wordcount`, `inbox-sweep`, `inbox-sync`, `log-mental-block`, `notion-issues-sweep`, `task-phases`, `tasks-to-dossier`) point at that one rule.

**Score:** 1

#### What makes this deploy extra special

The owner of a life hub on a markdown vault reads `Dossiers/Wedding` in a report instead of `obsidian://open?vault=...&file=Dossiers%2FWedding`, and the link still opens the note; the local bridge in their own lens can go.

**Score:** 2

#### Pull Request

Name a vault note by its readable path in a reply

Plugins: dkj-specialists-lifehub

[PR #4674](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4674)

---

