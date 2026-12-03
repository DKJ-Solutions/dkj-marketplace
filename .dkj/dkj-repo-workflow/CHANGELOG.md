# Changelog

## [Unreleased]

**2 / 2 minor entries** <!-- pending-tally -->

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

