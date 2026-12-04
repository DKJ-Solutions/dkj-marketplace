# Changelog

## [Unreleased]

**3 / 4 minor entries** <!-- pending-tally -->

### DEPLOY: fix/4821-always-on-token-factor · 20261204-094353Z

Every always-on token estimate (`measure-always-on`, the `always-on-sessioncheck` line, the budget
check's token figure, the dashboards) now uses 2.75 bytes/token, calibrated on the always-on documents
themselves, so it reads ~12% higher and close to what count_tokens reports. The byte budget itself is
unchanged.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

measure-context-lib: recalibrate the token factor on the always-on documents it prices

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers

[PR #4827](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4827)

---

### DEPLOY: feat/4819-people-database · 20261204-092848Z

The lifehub's information-architect manual now keeps people in a People store beside the topic tree, one page per person grouped by relation with ring, relation and contact as fields, instead of person dossiers in a ring tree; a story with someone stays a dossier and links to the person's page ([#4819](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4819)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who moved people out of the topic tree no longer keeps that placement as a local rule; Ian files a person in the People store from the shared manual.

**Score:** 2

#### Pull Request

Ian: people are their own database, not dossiers in the topic tree

Plugins: dkj-specialists-lifehub

[PR #4823](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4823)

---

### DEPLOY: docs/4813-dossier-branch-folders · 20261203-194210Z

The lifehub's information-architect manual now says how a dossier tree sits in folders: a branch with child dossiers gets one branch folder with the whole branch flat in it, a branch without children stays in the area folder, and never the whole tree as folders, so a re-parenting is rarely a move ([#4813](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4813)).

**Score:** 2

#### What makes this deploy extra special

A hub owner no longer keeps this folder rule as a local rule of their own; Ian follows it from the shared manual.

**Score:** 2

#### Pull Request

Ian's manual: dossier branches get one flat branch folder

Plugins: dkj-specialists-lifehub

[PR #4815](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4815)

---

### DEPLOY: fix/4812-vault-move-table-html-links · 20261203-193311Z

The lifehub `vault-move` skill now also rewrites a wikilink inside a markdown table cell (`[[old\|alias]]`) and an HTML internal link (`data-href` and `href`, keeping a URL-encoded `href` encoded), so a move no longer leaves those links dead ([#4812](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4812)).

**Score:** 2

#### What makes this deploy extra special

A vault owner who moves dossiers with tables or imported HTML links no longer repairs dead links by hand afterwards.

**Score:** 2

#### Pull Request

vault-move: rewrite table (\|) and HTML internal links

Plugins: dkj-specialists-lifehub

[PR #4814](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4814)

---

