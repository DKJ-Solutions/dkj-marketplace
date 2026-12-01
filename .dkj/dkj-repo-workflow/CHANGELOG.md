# Changelog

## [Unreleased]

**1 / 1 minor entry** <!-- pending-tally -->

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

