# Changelog

## [Unreleased]

**3 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4778-empty-idea-dossier · 20261203-133337Z

Ian's manual now holds that a dossier exists only once something is in it: an idea for a topic is a
line in its parent's text or a task card, and an existing empty *Idea* dossier (no children, next to no
text) has its name moved to its parent's text and is archived, not deleted. A person dossier and a
dossier embedding a table or view are not empty.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner no longer finds Ian creating skeleton dossiers ahead of time, which look like topics in
the file explorer while holding nothing, and Ian tidies the ones already there.

**Score:** 2

#### Pull Request

Ian: a dossier exists only once something is in it

Plugins: dkj-specialists-lifehub

[PR #4783](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4783)

---

### DEPLOY: feat/4777-unused-scripts-sessioncheck · 20261203-132612Z

A new session check, `unused-scripts-sessioncheck`, lists the scripts under `scripts/` that no hook,
CI workflow, skill or other script names and that neither Claude's transcripts of the checkout nor the
machine's shell history show being run. It only reports; a script kept on purpose goes in
`Get-UnusedScriptAllowlist` in `scripts/repo-config.ps1` with its reason.

**Score:** 3

#### What makes this deploy extra special

A maintainer of a repo running the workflow sees at session start which helper scripts have gone
unused, so they can delete them instead of reading, reviewing and keeping them in step with the rest.

**Score:** 2

#### Pull Request

Session check: repo scripts nothing has used

Plugins: dkj-repo-workflow

[PR #4785](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4785)

---

### DEPLOY: feat/4763-vault-move-script · 20261203-130652Z

The lifehub gains a `vault-move` skill: one script that moves a vault note or a dossier subtree and
rewrites every wikilink that carried the old path, with a dry run and refusals for anything that would
overwrite or leave the vault. Ian, who has no shell, now names each owed move and word count in his
deliverable for the main thread to run, instead of leaving a copy behind or counting by hand.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a vault no longer ends up with a duplicate note after Ian moves or archives a
dossier, and its links follow the move.

**Score:** 3

#### Pull Request

A vault-move script moves a note or subtree and rewrites its wikilinks, for agents without a shell

Plugins: dkj-specialists-lifehub

[PR #4772](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4772)

---

