# Changelog

## [Unreleased]

**13 / 15 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4594-agenda-vault-task-cards · 20261129-215742Z

`/agenda` creates a task card again when the Agenda lives in a markdown vault: the card is a file in the
vault's Tasks folder, linked to the Agenda file by a frontmatter wikilink, and a second run finds it
through that link instead of creating a duplicate
([`agenda`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/agenda/SKILL.md), #4594).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose Agenda moved to the vault (#4580) got no task card from `/agenda` at all; once
their Tasks folder is named in the settings, accepted actions land as cards again.

**Score:** 3

#### Pull Request

agenda: task cards for a vault Agenda

Plugins: dkj-subagents-lifehub

[PR #4606](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4606)

---

### DEPLOY: fix/4595-settings-lookup-static-boundaries · 20261129-214330Z

The lifehub `settings-lookup` page no longer lists which skills already write to a markdown vault
(#4595). That list went stale twice as the sibling vault branches landed and collided on the same
line; the page now says each skill's own step names its store.

**Score:** 1

#### What makes this deploy extra special

Prevents the next skill that moves to a vault from conflicting with every other branch on one shared line.

**Score:** 1

#### Pull Request

settings-lookup Boundaries line stops enumerating per-skill vault status

Plugins: dkj-subagents-lifehub

[PR #4605](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4605)

---

### DEPLOY: feat/4583-vault-placing-chain · 20261129-210014Z

Ian and Onyx (`dkj-subagents-lifehub`) now place in a markdown vault as well as in Notion, per database as
the consuming hub's facts name it: a row is a file with YAML frontmatter, a relation a wikilink with path,
and Ian searches names, frontmatter and full text before creating
([Ian's manual](../../plugins/dkj-subagents/dkj-subagents-lifehub/manuals/specialist-04-03-manual.md), #4583).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its dossiers, updates and library off Notion one database at a time, without the
placing chain blocking the move.

**Score:** 3

#### Pull Request

The placing chain (Ian, Onyx) places in a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4593](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4593)

---

### DEPLOY: fix/4601-orchestrator-add-repo-measured · 20261129-205451Z

The orchestrator skill no longer calls a preference line that names `add_repo` itself an unmeasured
candidate (#4601). It was measured three times and refused each time, so the skill now says only an
in-chat ask from the owner lets a no-repo session attach the marketplace, and stops sending sessions to
record results on the closed #4460.

**Score:** 2

#### What makes this deploy extra special

A no-repo chat session stops spending a refused `add_repo` attempt on preference wording and asks the
owner in the chat straight away.

**Score:** 1

#### Pull Request

Orchestrator skill: the add_repo-naming preference line is measured, not a candidate

Plugins: dkj-subagents-alpha

[PR #4604](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4604)

---

### DEPLOY: fix/4602-scheduled-task-pause-consent · 20261129-204137Z

The orchestrator skill now tells a chat session to list each scheduled task with its intended action
(pause, rewrite, delete) and get one in-chat yes before calling `update_trigger`, instead of acting on a
goal-level request and meeting classifier refusals; it also notes that a cloud task cannot reach a local
vault, so moving one there means recreating it with `requires_local_device`
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-alpha/skills/orchestrator/SKILL.md), #4602).

**Score:** 2

#### What makes this deploy extra special

A chat session moving the owner's scheduled tasks asks once, up front, instead of half-failing a batch of
calls and retrying the refusals.

**Score:** 2

#### Pull Request

Pausing or rewriting a scheduled task: list it, then one in-chat yes

Plugins: dkj-subagents-alpha

[PR #4603](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4603)

---

### DEPLOY: feat/4581-ai-radar-vault · 20261129-202302Z

`ai-radar` in `dkj-subagents-lifehub` now also writes a life hub's AI dossier kept as markdown files in a
vault: it searches the dossier folder locally for duplicates and adds each item with an append-only edit
of the file, newest first, as before; the settings say which store holds the dossier
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/ai-radar/SKILL.md), #4581).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its AI dossier off Notion, and its scheduled `ai-radar` run keeps filling it from the
local vault.

**Score:** 3

#### Pull Request

ai-radar writes to a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4591](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4591)

---

### DEPLOY: fix/4598-sync-main-squash-assert-diagnostic · 20261129-192702Z

When the `recbase/squash` merge assert in `sync-main.tests.ps1` fails, it now prints the run's exit code,
the calls the fake `gh` recorded and the run's last lines (#4598). It failed once under the 15-lane local
gate and passed alone, with nothing printed to explain why.

**Score:** 1

#### What makes this deploy extra special

N/A: a test-suite diagnostic in this repo only.

**Score:** N/A

#### Pull Request

sync-main suite: the recbase/squash assert prints what it saw when it fails

[PR #4600](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4600)

---

### DEPLOY: feat/4584-dossier-wordcount-vault · 20261129-191422Z

`dossier-wordcount` works on a dossier kept in a markdown vault as well as in Notion (#4584). The settings
name the vault folder and the frontmatter key; the writer passes the dossier file to the counter with the
new `-SkipFrontmatter` switch, so the properties are never counted, and writes the count back as one key
edit. The recount mode lists the folder instead of querying Notion. The count is still written rather
than computed in a view, so both stores keep one counting rule.

**Score:** 2

#### What makes this deploy extra special

A life hub moving its dossiers to a vault keeps the word count and the split threshold working there,
without a second counter.

**Score:** 2

#### Pull Request

dossier-wordcount on a markdown vault

Plugins: dkj-subagents-lifehub

[PR #4599](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4599)

---

### DEPLOY: feat/4586-inbox-sweep-vault · 20261129-185952Z

`inbox-sweep` in `dkj-subagents-lifehub` now also works with a life hub whose databases sit in a markdown
vault: it searches the vault folder before placing, re-reads the written file before it archives a
thread, and needs Notion only for a destination still kept there; the settings say which store holds
each database ([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/inbox-sweep/SKILL.md), #4586).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its dossiers, Agenda or tasks out of Notion one at a time and keep sweeping its inbox
to zero, with the archive gate still proving each fact landed.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: inbox-sweep verifies against a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4597](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4597)

---

### DEPLOY: feat/4585-mental-block-vault · 20261129-185513Z

`log-mental-block` in `dkj-subagents-lifehub` now also keeps its journal in a markdown vault: each stuck
moment is one file in a folder the settings name, its numbers as frontmatter and its chapter as the body;
the steps and the follow-up are unchanged
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/log-mental-block/SKILL.md), #4585).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its Momenten journal off Notion without losing the stuck button.

**Score:** 3

#### Pull Request

log-mental-block writes to a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4596](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4596)

---

### DEPLOY: feat/4580-agenda-sync-vault · 20261129-183924Z

`agenda-sync` and `agenda` in `dkj-subagents-lifehub` now also work on a life hub's Agenda kept as
markdown files in a vault: the sync reads the files locally, writes a new event as a new file and an
update as frontmatter keys, and still deletes nothing; the settings say which store holds the Agenda
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/agenda-sync/SKILL.md), #4580).

**Score:** 3

#### What makes this deploy extra special

A life hub can move its Agenda out of Notion and keep the unattended calendar sync running, without
Notion's hourly quota.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: agenda-sync writes to a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4592](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4592)

---

### DEPLOY: feat/4579-vault-issues-sweep · 20261129-174409Z

`notion-issues-sweep` in `dkj-subagents-lifehub` now also works off a life hub's Issues kept as markdown
files in a vault: it reads the open files locally, closes an issue with one file edit, and files a new
issue as a new file with the next number; the settings say which store holds them
([`SKILL.md`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/notion-issues-sweep/SKILL.md), #4579).

**Score:** 3

#### What makes this deploy extra special

A life hub that moved its Issues to a vault drops its local bridge skill and sweeps them with the shared
one, without Notion's hourly quota.

**Score:** 3

#### Pull Request

dkj-subagents-lifehub: issues sweep on a markdown vault, not only Notion

Plugins: dkj-subagents-lifehub

[PR #4590](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4590)

---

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

