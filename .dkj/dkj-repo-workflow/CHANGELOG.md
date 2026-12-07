# Changelog

## [Unreleased]

**16 / 17 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4871-opportunities-property · 20261207-072326Z

Ian's manual and the shared vault schema now give a hub page or container an `Opportunities` property: one dated line per gap a specialist noticed, removed once resolved, absent when none is open (#4871).

**Score:** 1

#### What makes this deploy extra special

A vault owner sees on the page itself what a specialist found missing, instead of a gap going unnoticed.

**Score:** 3

#### Pull Request

A page or container carries an Opportunities property for the gaps a specialist notices

Plugins: dkj-specialists-lifehub

[PR #4883](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4883)

---

### DEPLOY: feat/4873-container-shows-children · 20261206-133033Z

Ian's manual now has every container show its children on its own page, at every level: per-child headings with a view for a container of containers, one `Children` view for a container of content (#4873).

**Score:** 1

#### What makes this deploy extra special

A vault owner sees what hangs under every container on the container's own page, not only under the roots.

**Score:** 3

#### Pull Request

Every container shows its children on its own page, at every level

Plugins: dkj-specialists-lifehub

[PR #4885](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4885)

---

### DEPLOY: feat/4872-container-folders · 20261206-132521Z

Ian's manual now gives a container with stories under it a folder of its own inside its branch folder, so each story sits in the folder of the container it hangs under (#4872).

**Score:** 1

#### What makes this deploy extra special

A vault owner's file explorer shows each story inside its own container's folder, instead of mixed in with sibling containers.

**Score:** 3

#### Pull Request

A container with stories under it gets its own folder inside the branch folder

Plugins: dkj-specialists-lifehub

[PR #4884](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4884)

---

### DEPLOY: feat/4870-no-log-on-container · 20261206-132120Z

`tasks-to-dossier` no longer writes a log line or heading on a container (a page whose `Children` is not empty): such a card only gets its processed box ticked, and the report names it (#4870).

**Score:** 1

#### What makes this deploy extra special

A vault owner's container pages stop growing a completed-tasks heading that has to be removed by hand after every run.

**Score:** 3

#### Pull Request

tasks-to-dossier does not log on a container

Plugins: dkj-specialists-lifehub

[PR #4882](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4882)

---

### DEPLOY: feat/4869-english-formula-names · 20261206-130850Z

Ian's manual now writes the name of every formula a `.base` view shows, sorts on or groups by in English, like a property name, and renames it together with every `formula.<name>` that reads it (#4869).

**Score:** 1

#### What makes this deploy extra special

A vault owner's tables stop mixing English property columns with formula columns in another language.

**Score:** 2

#### Pull Request

Formula names shown in a .base view are English too

Plugins: dkj-specialists-lifehub

[PR #4881](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4881)

---

### DEPLOY: feat/4868-summary-not-subtitle · 20261206-130313Z

Ian's manual now keeps a folder note's `Summary` from opening with its `Subtitle`: it starts where the subtitle stops, or names the folder's contents (#4868).

**Score:** 1

#### What makes this deploy extra special

A vault owner's folder notes stop repeating their one-line subtitle as the first words of the summary.

**Score:** 2

#### Pull Request

A folder note's Summary never begins with its Subtitle

Plugins: dkj-specialists-lifehub

[PR #4880](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4880)

---

### DEPLOY: feat/4867-summary-blurb · 20261206-125839Z

Ian's manual now writes a `Summary` as a back-cover blurb -- 2 to 5 sentences on what the content is about -- with no renames, moves, dates or issue numbers and no list of children or links; history goes in the Logbook (#4867).

**Score:** 1

#### What makes this deploy extra special

A vault owner's Summaries say what a page is about instead of accumulating a log of restructures.

**Score:** 2

#### Pull Request

A Summary is a back-cover blurb, never a change log

Plugins: dkj-specialists-lifehub

[PR #4879](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4879)

---

### DEPLOY: feat/4866-avoid-chase-summary · 20261206-125317Z

Ian's manual now has a needs-based root state its Avoid trigger and its Chase side in one Summary sentence instead of two headings in its body (#4866).

**Score:** 1

#### What makes this deploy extra special

A vault owner sees both sides of each need wherever the root is listed, and every root page loses two headings.

**Score:** 2

#### Pull Request

Avoid and Chase live in a root's Summary, not as headings

Plugins: dkj-specialists-lifehub

[PR #4878](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4878)

---

### DEPLOY: feat/4865-no-summary-echo · 20261206-124732Z

Ian's manual and the shared vault schema now leave a page's opening paragraph out when it only repeats the page's `Summary` property; it is written only when it says more (#4865).

**Score:** 1

#### What makes this deploy extra special

A vault owner's pages stop showing the same summary twice, once in the properties panel and once under the title.

**Score:** 2

#### Pull Request

A page has no opening paragraph when it only repeats the Summary property

Plugins: dkj-specialists-lifehub

[PR #4877](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4877)

---

### DEPLOY: feat/4864-root-container · 20261206-122338Z

Ian's and Onyx's manuals now say how a root container is laid out: one heading per area subfolder with its `Subtitle` and a view of the database's `.base`, and no closing connections callout -- its links stay in the properties panel (#4864).

**Score:** 1

#### What makes this deploy extra special

A vault owner's root pages stop repeating their strong links in a callout; the properties panel is the one place for them.

**Score:** 2

#### Pull Request

A root container shows a view per subfolder and has no connections callout

Plugins: dkj-specialists-lifehub

[PR #4876](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4876)

---

### DEPLOY: feat/4863-bundling-views · 20261206-120103Z

Ian's manual now has a folder that bundles databases show each one through a view of the folder's own `.base` -- one view per database, the same columns in each -- instead of embedding every database's `.base` whole, and gives each database folder a folder note that the heading links to (#4863).

**Score:** 1

#### What makes this deploy extra special

A vault owner's container pages read as one table set with matching columns, instead of a stack of unrelated tables whose own view tabs sometimes render empty.

**Score:** 2

#### Pull Request

A bundling folder shows its databases through views of its own base

Plugins: dkj-specialists-lifehub

[PR #4875](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4875)

---

### DEPLOY: feat/4862-skip-folder-note · 20261206-115317Z

The vault skills that read a database folder as rows -- `agenda-sync`, `agenda` and `inbox-sweep` --
now skip that folder's own folder note (`<folder>/<folder>.md`), so a sync never gives it a `Google ID`
or moves it into a grouping subfolder (#4862).

**Score:** 1

#### What makes this deploy extra special

A vault owner who gave a database folder its own folder note no longer needs a bridge in their own
`agenda-sync` settings to keep the sync from treating that page as an Agenda row.

**Score:** 2

#### Pull Request

Vault skills skip a database folder's own folder note

Plugins: dkj-specialists-lifehub

[PR #4874](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4874)

---

### DEPLOY: docs/4860-container-parent · 20261205-204416Z

The life-hub specialist Ian now gives every container (a folder note) a `Parent` link to the container
above it, everywhere, and keeps `Folder` for subpages alone, so one property no longer carries two
meanings. His manual also names the generic `.base` filter that keeps containers out of their own
table ([#4860](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4860)).

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

lifehub: a container points up with Parent, never Folder

Plugins: dkj-specialists-lifehub

[PR #4861](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4861)

---

### DEPLOY: docs/4858-folder-note-children · 20261205-200537Z

Inside this repo, one sentence more in the lifehub writer's manual; nothing else moves.

**Score:** 1

#### What makes this deploy extra special

In a life hub, a folder note over subfolders now fills its `Children` property with the same targets as
its per-subfolder headings, in the same order, instead of leaving it `[]` on some notes and filled on
others ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4858).

**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a folder note's Children lists the same targets as its per-subfolder headings

Plugins: dkj-specialists-lifehub

[PR #4859](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4859)

---

### DEPLOY: docs/4856-shared-base-schema · 20261205-192239Z

Inside this repo, the writers' schema page gets one lookup more; nothing else moves.

**Score:** 1

#### What makes this deploy extra special

A life hub can keep one shared base schema above several page databases: the base fields, their order,
the page body shape and the folder-note shape. Writers now read the nearest `_rules.md` above a database
as inherited, with the database's own file winning on a conflict
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)).
Ian writes pages and folder notes in that shape, and Onyx treats a connection line without a reason as
owed work (#4856).

**Score:** 3

#### Pull Request

lifehub: a shared base schema above several databases

Plugins: dkj-specialists-lifehub

[PR #4857](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4857)

---

### DEPLOY: fix/4853-cut-certificate-waits-on-running-run · 20261205-164011Z

A cut on a freshly merged trunk now waits for the main-push run while its shards are still running
(within the first round's five-minute bound) instead of giving up after about two minutes and running the
full local gates. At v8.7.0 that would have saved about seven minutes of local gates.

**Score:** 3

#### What makes this deploy extra special

A consumer cutting a release right after a merge now has its gates stood down by CI's green, where it
used to re-run them locally. When the certificate is refused, the refusal now names the cause, timing or a
run that finished without the check, instead of pointing at the ruleset.

**Score:** 2

#### Pull Request

cut-release: the CI certificate waits while the main-push run is still running, instead of giving up before its summary check registers

Plugins: dkj-repo-workflow

[PR #4855](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4855)

---

### DEPLOY: docs/4852-folder-note-subtitle · 20261205-162201Z

Inside this repo, one manual rule more; nothing else moves.

**Score:** 1

#### What makes this deploy extra special

A life hub's folder notes now carry a one-line `Subtitle`, and the overview page shows that line under
each heading instead of the full summary, so a new folder gets its subtitle and its overview line in the
same turn. The `Containers` view shows the `Subtitle` column, and container tables gain a `Container`
column ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), #4852).

**Score:** 3

#### Pull Request

lifehub: folder notes carry a one-line Subtitle, shown under their heading on the overview page

Plugins: dkj-specialists-lifehub

[PR #4854](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4854)

---

