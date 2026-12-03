# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

