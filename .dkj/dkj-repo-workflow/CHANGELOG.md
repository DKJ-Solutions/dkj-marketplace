# Changelog

## [Unreleased]

**2 / 3 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4582-lifehub-vault-settings · 20261129-170815Z

Every `dkj-subagents-lifehub` skill now reads its settings from a markdown vault first, as a file
`Instellingen <skill>.md` in a folder the consuming repo names, and falls back to the Notion page as before
([`settings-lookup.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/agenda-sync/settings-lookup.md), #4582).

**Score:** 3

#### What makes this deploy extra special

A life hub moving off Notion keeps its skills' settings in its own vault, without a local bridge.

**Score:** 3

#### Pull Request

lifehub skills read their settings from a markdown vault, Notion as fallback

Plugins: dkj-subagents-lifehub

[PR #4589](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4589)

---

### DEPLOY: feat/4576-remove-sweep-redirects · 20261129-170237Z

The three `issues-sweep` redirect skills that #4575 left behind are gone, one release after the
rename, as they announced. Admin's logbook still recognises the old command names in past
transcripts.

**Score:** 1

#### What makes this deploy extra special

`/dkj-repo-workflow:issues-sweep`, `issues-sweep-decisions` and `issues-sweep-reviews` no longer
exist: type `/dkj-repo-workflow:github-issues-sweep` (and its `-decisions` / `-reviews` siblings)
instead.

**Score:** 2

#### Pull Request

Remove the issues-sweep redirect skills

Plugins: dkj-repo-workflow

[PR #4588](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4588)

---

### DEPLOY: fix/4578-guard-backtick-escape · 20261129-165713Z

The trunk guard now lets a `release:` or `fold:` commit through when its `-m` adds a trailer with
PowerShell's backtick-n escape (#4578). It judges the literal text before the first backtick or `$`, and a
refused message now names the two-`-m` form.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

guard-working-copy reads a backtick escape in -m as literal

Plugins: dkj-repo-workflow

[PR #4587](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4587)

---

