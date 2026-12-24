# Changelog

## [Unreleased]

**7 / 7 minor entries** <!-- pending-tally -->

### DEPLOY: feat/admin-off-at-session-start · 20261224-130724Z

Admin and a repo's product server no longer start at session start. The dev-preview hook ends in the shell,
before PowerShell starts, unless `DKJ_DEV_PREVIEW` is `1`. This replaces the "every session" half of #3643: the
servers, their pages and `Get-DevPreview` are unchanged.

**Score:** 3

#### What makes this deploy extra special

A session starts without the Admin and product servers, and without the line that linked them. **To keep
them**, set `"env": { "DKJ_DEV_PREVIEW": "1" }` in `~/.claude/settings.json` or in one repo's
`.claude/settings.json`. To start them once, run the plugin's `hooks/dev-preview-sessionstart.ps1` from the
repo's root.

**Score:** 4

#### Pull Request

Admin and the product no longer start at session start

Plugins: dkj-repo-workflow

[PR #5394](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5394)

---

### DEPLOY: feat/5392-chapter-links-in-prose · 20261224-104456Z

A page in a life hub's own-life chapter layer no longer has a *See also* section (#5392). A link to
another chapter, an event, a list or a source stands in the sentence where the connection plays; one that
fits no sentence does not belong there. `obsidian-mine-audit` reports a chapter that carries the section,
and `vault-check` can count links anywhere in a chapter's body (`-BodyLinkFolder`), its log trail left
out. Wiki pages and research reports keep *See also*. `vault-check -AllLinks` also stops reporting a
contents line as a dead link.

**Score:** 3

#### What makes this deploy extra special

Your chapters read as a biography, without a list of links at the end. **To adopt it**, pass the
own-life folder to `vault-check` as `-BodyLinkFolder` instead of `-SeeAlsoFolder`, or chapters without the
section read as orphans. The `see also heading` setting of `obsidian-mine-audit` keeps its name and now
means the opposite: chapters that still have the section are reported until their links move into the
prose. A hub's own bridge rule for this can go.

**Score:** 4

#### Pull Request

A chapter has no See also section: its links live in the prose

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5393](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5393)

---

### DEPLOY: docs/5390-one-form-per-folder · 20261223-160047Z

In a markdown vault all notes in a folder now share one form (#5390): the same kind of file name and the
same properties, each of which every note can fill in. A fact that fits only some notes goes in an info
table in the text, and a value that changes or is sorted on goes in a list page that links to the note.
Different kinds of notes may share a folder, told apart by one `Kind` property with a view per kind.
Fields a rule or a skill reads by name stay, and a hub's schema is followed until the hub changes it.

**Score:** 2

#### What makes this deploy extra special

A hub's folders get a short property panel that reads the same on every note, and Ian no longer adds a
property that stays empty on most of them. An existing hub changes nothing until it edits its schema.

**Score:** 2

#### Pull Request

All notes in a folder share one form, with properties every note can fill in

Plugins: dkj-specialists-lifehub

[PR #5391](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5391)

---

### DEPLOY: feat/5387-close-tasks · 20261223-091807Z

The life hub skill `tasks-to-dossier` is now called `close-tasks` (#5387). What it does is unchanged: it
closes finished task cards, with a completion date and a log note, or a dossier line under the container
tree. A settings file under the old name is still read.

**Score:** 2

#### What makes this deploy extra special

**You must act if a scheduled task runs this skill**: change `tasks-to-dossier` to `close-tasks` in that
task on every computer, or the daily run stops. Nothing else is required. The settings file keeps
working under its old name, existing logs keep the carrier `tasks-to-dossier`, and a hub whose carrier
is a choice list can add `close-tasks` when it likes.

**Score:** 5

#### Pull Request

tasks-to-dossier is now close-tasks

Plugins: dkj-specialists-lifehub

[PR #5389](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5389)

---

### DEPLOY: docs/5385-no-link-lists-in-properties · 20261223-090106Z

In a markdown vault a note no longer carries a list of links in its properties (#5385). A source goes in
the text: under *Bibliography* in a report, under *Sources* in any other note. A related note goes under
*See also*, strong and weak links included. A relation with a meaning of its own, such as a log's
`About`, stays a property. A hub whose schema still declares link properties follows its schema until it
drops them.

**Score:** 2

#### What makes this deploy extra special

The property panel of a hub's notes stays short, and a reader of a report or its PDF sees the sources.
A hub that drops its link properties names its node folders in `vault-check`'s `-SeeAlsoFolder`, so its
orphan check keeps working.

**Score:** 2

#### Pull Request

No list of links in a note's properties: sources and related notes go in the text

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5388](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5388)

---

### DEPLOY: docs/5384-thesis-structure · 20261223-084147Z

A thesis-style report now follows the order of a real-world thesis: title, table of contents, *Summary*,
numbered chapters, *Bibliography*, *Appendices*, then *See also* and the edit history. The *About this
report* section, the *Foreword* and the introductory paragraph are gone; the title-page data are the
note's properties. The link from a report to the owner's chapter follows the field name in the hub's
schema instead of a hard-coded `Parent` (#5384).

**Score:** 2

#### What makes this deploy extra special

A new report by the long-form writer reads like a real thesis, and a life hub that kept this form in its
own rules as a bridge can drop it. Existing reports are not rewritten.

**Score:** 2

#### Pull Request

The thesis structure follows real-world theses

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5386](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5386)

---

### DEPLOY: fix/5382-robot-not-ready-parked-issue · 20261222-082653Z

The robot's round (`bwj-asana-sweep`) now agrees with `asana-intake` on a card that has no issue yet
and is not ready: it files the issue already parked on the requester (the stage map's
`NeedsInfoLabel`), leaves the card in `NeedsInfo`, and posts its question on the card. When the card
comes back with an answer, the round judges readiness again and lifts the label before building
(#5382). Before, the round filed nothing, so the requester's answer had no issue to land on.

**Score:** 2

#### What makes this deploy extra special

A store whose robot round meets a not-ready card now gets a GitHub issue parked on the requester instead
of nothing, the same as an intake run by hand.

**Score:** 2

#### Pull Request

bwj-asana-sweep: a not-ready card with no issue files a parked issue, as asana-intake says

Plugins: dkj-repo-workflow

[PR #5383](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5383)

---

