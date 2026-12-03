# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

