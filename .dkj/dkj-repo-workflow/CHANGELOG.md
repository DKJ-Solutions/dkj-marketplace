# Changelog

## [Unreleased]

**20 / 21 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4765-store-neutral-manuals · 20261203-123917Z

Astrid's and Hugo's manuals now describe `agenda-sync`, `inbox-sweep` and `log-mental-block` as
working on the hub whichever store it is (Notion or a markdown vault), with their settings found as
`settings-lookup.md` says, instead of as Notion-only.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose hub is a vault no longer has Astrid or Hugo conclude from their own manual that
these skills need Notion, and stop or look for Notion instead of running them.

**Score:** 2

#### Pull Request

Astrid's and Hugo's manuals describe the vault-capable skills store-neutrally

Plugins: dkj-specialists-lifehub

[PR #4771](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4771)

---

### DEPLOY: docs/4764-git-line-only-in-repo · 20261203-123350Z

Ian and Onyx no longer carry a `git status` + `git branch` step they cannot run: the branch rule now
applies only where the brain lives in the repo, the main thread runs the check before deploying them, and
a vault or Notion store has no branch
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[`specialist-04-04-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-04-manual.md), #4764).

**Score:** 1 -- it prevents Ian or Onyx stalling on a git step their tools refuse, or looking for a
branch on a store outside the repo.

#### What makes this deploy extra special

A lifehub user whose hub lives in a vault or Notion no longer sees Ian or Onyx ask about a branch.

**Score:** 1

#### Pull Request

Ian and Onyx: the branch check applies only where the brain lives in the repo

Plugins: dkj-specialists-lifehub

[PR #4770](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4770)

---

### DEPLOY: fix/4762-references-hand-back-on-vault · 20261203-121812Z

A specialist told to keep its references itself (the shared `knowledge-lookup` block, and Rutger's
own pages) now hands a row back to whoever places its material when it cannot **write** to the store,
and the text says plainly that a markdown vault is such a store for a specialist without `Write` or
`Edit`. Before, *cannot reach* read as satisfied by being able to read the vault.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose References store is a vault gets new reference rows from Fiona, Hugo and Rutger
handed to Ian to place, as the playbook now says, without a repo lens having to override the shared
instruction.

**Score:** 2

#### Pull Request

A specialist without a file tool hands its reference rows back on a vault store

Plugins: dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-lifehub

[PR #4769](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4769)

---

### DEPLOY: feat/4759-issues-sweep-waits-on · 20261203-121404Z

`obsidian-issues-sweep` honours a dependency between hub issues: where the settings name a waits-on
property, an issue linking another that is still open is skipped and reported as waiting, so a sweep on a
second machine no longer works it first
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep/SKILL.md), #4759).

**Score:** 2 -- an ordering between two issues was expressible only by holding one back by hand.

#### What makes this deploy extra special

A lifehub user can mark a hub issue as waiting on another by naming a waits-on property in the sweep's
settings; without it nothing changes.

**Score:** 2

#### Pull Request

obsidian-issues-sweep honours a waits-on property between issues

Plugins: dkj-specialists-lifehub

[PR #4768](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4768)

---

### DEPLOY: feat/4758-agenda-gift-ideas · 20261203-115737Z

Astrid's `agenda` skill now connects the Agenda to a lifehub's gift-ideas store, where the settings name
one: before a birthday or another gift occasion it proposes thinking of an idea when none is chosen or
bought yet, and after the date it asks for each bought idea whether it was given, setting *given* and
the date only on the owner's yes.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner's gift history fills itself as the birthdays pass, instead of staying empty.

**Score:** 3

#### Pull Request

The agenda skill asks for a gift idea before a birthday, and marks a gift as given after it

Plugins: dkj-specialists-lifehub

[PR #4767](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4767)

---

### DEPLOY: docs/4774-shorten-skill-descriptions · 20261203-114926Z

Eleven of the longest model-invocable skill descriptions are shortened to about 150 characters each, so
check 48's sum drops from ~9,910 to ~9,120 of its 10,000 ceiling and the next new skill fits without
trimming somebody else's (#4774).

**Score:** 2 -- it frees about 790 characters of the listing budget, which was full enough that every new
skill had to shorten another one in its own branch.

#### What makes this deploy extra special

N/A -- each skill still triggers on the same phrases; only its one-line listing text is shorter.

**Score:** N/A

#### Pull Request

Shorten the longest model-invocable skill descriptions to free the listing budget

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-lifehub

[PR #4776](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4776)

---

### DEPLOY: docs/4757-name-stands-alone · 20261203-114749Z

Ian's manual now has the rule that a dossier name says on its own what it is about, read with no path
beside it: a generic word such as *Considerations* or *Products* gets its subject folded in
(AI › AI-products). *No word twice in a dossier's path* (#4380) makes that its one exception, and
the two-word limit counts a closed compound as one word.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose dossiers are found through search, the quick switcher, links and the graph view
gets names Ian creates that are readable there, instead of a row of identical *Setup* and *Sources*
entries that only make sense inside their folder.

**Score:** 2

#### Pull Request

A dossier name says on its own what it is about

Plugins: dkj-specialists-lifehub

[PR #4766](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4766)

---

### DEPLOY: docs/4755-one-place-per-person · 20261203-113104Z

Ian's manual now gives a person one place in a life hub, their person dossier: another store names them
with a relation, stable per-person facts (gift occasions, wish list) are a section of that dossier rather
than a `Gifts <person>` child, and the gift-ideas store is grouped by year of its added date instead of
per recipient
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4755).

**Score:** 2 -- it replaces the per-recipient folders of #4667 and the gifts child dossier of #4504,
which made one person exist three times in a consumer hub.

#### What makes this deploy extra special

A lifehub user's gift ideas are filed by year and linked to the person's dossier; an existing vault
keeps its per-person folders until the owner moves them.

**Score:** 2

#### Pull Request

Ian: a person has one place in the hub, their person dossier

Plugins: dkj-specialists-lifehub

[PR #4761](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4761)

---

### DEPLOY: feat/4756-empty-dossier-layer · 20261203-111457Z

Ian (lifehub) now treats an intermediate dossier layer with no text of its own and fewer than two
dossiers under it as one that does not exist: its children move up to the layer above, and the empty
layer is archived rather than deleted. A root of the tree is exempt.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner's dossier tree stops growing paths of empty layers that only hold one child.

**Score:** 2

#### Pull Request

A dossier layer with no own text and fewer than two children does not exist

Plugins: dkj-specialists-lifehub

[PR #4760](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4760)

---

### DEPLOY: feat/4753-nested-store-grouping · 20261203-104052Z

A lifehub store may now declare a nested grouping: per value of its first grouping, a second level by
the year or the month of a date field (with a folder-name pattern such as `MM <month name>`). Such a
store is read two levels deep and new or moved rows go into the second-level folder; every other store
is still read one level deep. `agenda-sync` and every other vault reader follow the same rule.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner can split a growing Agenda folder (one-off appointments by year, yearly ones by month)
without the next sync missing those rows and recreating them flat.

**Score:** 3

#### Pull Request

A store may declare a nested grouping, read two levels deep

Plugins: dkj-specialists-lifehub

[PR #4754](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4754)

---

### DEPLOY: feat/4749-vault-schema-beside-database · 20261203-014945Z

`vault-schema.md` now finds a database's schema file beside the database, as
`<database folder>/_rules.md` (the layout Ian's manual prescribes), and falls back to a schema folder
the consumer names. A choice table's colour column is now optional, and Ian's manual names both places,
so the two pages agree.

**Score:** 3

#### What makes this deploy extra special

A lifehub vault that keeps its schema files beside each database, as the manual says to, has those
field rules and allowed values read by every writer before it writes. Until now no writer found them.

**Score:** 3

#### Pull Request

vault-schema finds a database's schema file beside it (<folder>/_rules.md), with a named schema folder as the alternative

Plugins: dkj-specialists-lifehub

[PR #4752](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4752)

---

### DEPLOY: feat/4747-agenda-column-names-from-settings · 20261203-014442Z

The `agenda` skill now takes its Agenda column names from **Instellingen agenda-sync**, the same
contract `agenda-sync` already uses, with today's names as the default where a setting is absent. A
column that no row carries under its name is reported in one line instead of being read as empty.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner who renames an Agenda column (`Vooraf (dagen)` to `Vooraf`, say) changes it in one
settings page, and `/agenda` no longer silently falls back to a 21-day lead time for every row.

**Score:** 2

#### Pull Request

The agenda skill reads its Agenda column names from the settings, as agenda-sync does

Plugins: dkj-specialists-lifehub

[PR #4751](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4751)

---

### DEPLOY: feat/4746-agenda-sync-same-title-suffix · 20261203-013016Z

`agenda-sync` now names a vault row whose title another row in the folder already carries with a
suffix taken from the event itself: the quarter or month for a periodic series, the start hour for a
same-day series at another time, otherwise the date, and never an id or hash. An update compares the
title without that suffix, so a later run no longer renames a suffixed row back to the bare title.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner with several Google series under one title gets readable, distinct file names in the
vault, and the names they fixed by hand stay fixed after the next sync.

**Score:** 2

#### Pull Request

agenda-sync names same-title vault rows by period or hour and keeps that suffix

Plugins: dkj-specialists-lifehub

[PR #4750](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4750)

---

### DEPLOY: docs/4745-dossier-aliases · 20261203-005626Z

Ian's manual now has him set `aliases` on a vault dossier: a person dossier gets the person's full
name where the dossier or a linked source states it plus any nickname the owner gives, and a dossier
named by an abbreviation gets its spelled-out form; an alias also counts for the one-name test
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4745).

**Score:** 1 -- it prevents a duplicate dossier made under a second name, which a consumer vault
risked because no dossier carried an alias and the quick switcher found a person by first name only.

#### What makes this deploy extra special

A lifehub user on a markdown vault finds a person dossier by full name or nickname once Ian has placed
or touched it; a Notion hub is unchanged.

**Score:** 1

#### Pull Request

Ian: a vault dossier carries aliases for its other names

Plugins: dkj-specialists-lifehub

[PR #4748](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4748)

---

### DEPLOY: feat/4742-ian-split-full-folder · 20261203-004511Z

Ian now keeps a folder a person browses within one screen: above a threshold the hub's settings name, he
splits it into subfolders along a field that never changes, as the grouping rule already describes, and
records that grouping. A year folder never counts as full, and a split never puts a row past the
one-level read, so a full group subfolder is reported instead of split again
([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4742).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner who names a threshold (about 30 notes is one screen in Obsidian's file explorer) gets
folders that fit one screen instead of a dossier area that scrolls for two; an owner who names none sees
no change.

**Score:** 2

#### Pull Request

Ian splits a folder that no longer fits one screen, at a threshold the hub declares

Plugins: dkj-specialists-lifehub

[PR #4744](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4744)

---

### DEPLOY: feat/4740-agenda-sync-fold-same-title · 20261203-004109Z

`agenda-sync` now folds Google series with the same title, recurrence rule and calendar that differ only
in their time of day into **one** Agenda row: the start times as a list in the time property, the series
ids as a list in `Google ID`, matched on any of them, so a later run updates that one row. Rows made
before the fold are merged into one and the rest marked Vervallen, and the run's report names every fold
(#4740).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner who set up one habit as a series per hour sees a single row for it in the Agenda and the
quick switcher after the next sync, with every time on it, instead of N identical rows with suffixed file
names.

**Score:** 3

#### Pull Request

agenda-sync folds same-title series that differ only in time of day into one row

Plugins: dkj-specialists-lifehub

[PR #4743](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4743)

---

### DEPLOY: feat/4739-agenda-sync-date-and-time · 20261202-221722Z

In a markdown vault, `agenda-sync` now writes **Datum** as a plain date and a timed event's start time in
its own property (`Tijd` by default, `"HH:MM"` in the settings' time zone), so the Agenda no longer mixes
datetimes into a property other databases hold as dates, and a view sorts and filters it correctly again.
The Notion path is unchanged unless the settings name a time property there
(#4739).

**Score:** 2

#### What makes this deploy extra special

A lifehub user with a vault Agenda sees timed events keep a plain date after the next sync, with the
start time beside it, so a `.base` view over Datum sorts and filters as it did before the datetimes
arrived. A settings file that names its own time property or time zone is honoured; one that names
neither gets `Tijd`.

**Score:** 3

#### Pull Request

agenda-sync writes Datum as a date and the start time in its own property

Plugins: dkj-specialists-lifehub

[PR #4741](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4741)

---

### DEPLOY: feat/4736-knowledge-lookup-for-five · 20261202-215926Z

Ian, Onyx, Astrid, Paula and Auden now carry the `knowledge-lookup` block, so in a life hub they read
the references linked to them before going to the web, and end with the `References:` line
measure-references counts
([`knowledge-lookup.md`](../../plugins/dkj-specialists/specialist-shared/knowledge-lookup.md), #4736).
A specialist without a canon page starts at its references.

**Score:** 3 -- a life-hub user who linked references to these five sees them used the first time one
of them works on a question those references answer.

#### What makes this deploy extra special

Rows a life-hub owner links to these specialists (the Obsidian help pages, for one) now reach their work
instead of sitting unread.

**Score:** 2

#### Pull Request

knowledge-lookup for Ian, Onyx, Astrid, Paula and Auden

Plugins: dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-lifehub

[PR #4738](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4738)

---

### DEPLOY: docs/4735-no-name-twice-in-a-path · 20261202-215129Z

Ian's manual now holds every path in a life hub to the #4380 rule, not only dossier names: no folder or
file repeats a whole name already higher in its own path, a folder note (`Body/Body.md`) excepted
([`specialist-04-03-manual.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4735).

**Score:** 1 -- it prevents a layout like `Dossiers/_rules/Dossiers.md`, which a consumer vault built
once per database before the owner spotted it in the file explorer.

#### What makes this deploy extra special

A lifehub user whose specialists create folders or files gets paths without a repeated name; nothing
changes in an existing vault.

**Score:** 1

#### Pull Request

Ian: no path in the hub holds the same name twice

Plugins: dkj-specialists-lifehub

[PR #4737](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4737)

---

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

