# Changelog

## [Unreleased]

**14 / 18 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4664-asana-message-names-assignee · 20261201-115550Z

The Asana comment `asana-closed-message` posts now names the issue's assignees after its header (`— GitHub automation 🤖, for <login>`), mentioning them in Asana where the repo's new optional `Get-AsanaUserMap` maps their GitHub login to an Asana user (#4664). A deliberate amendment of the #2656 header wording; an issue without an assignee keeps the header unchanged.

**Score:** 2

#### What makes this deploy extra special

A BWJ store's colleagues who read only Asana now see who did the work on a closed, on-hold or reopened ticket instead of every message reading as the token owner's. To get it, re-copy `asana-closed-message.yml` from the template (the session check reports it as differing) and optionally add `Get-AsanaUserMap` to `scripts/repo-config.ps1` for clickable mentions.

**Score:** 3

#### Pull Request

asana-closed-message: name the issue's assignee in the Asana comment

Plugins: dkj-repo-workflow-bwj

[PR #4668](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4668)

---

### DEPLOY: docs/4670-store-grouping-subfolders · 20261201-114444Z

Ian's manual now lets a life hub's settings name a grouping per store (a select field, the year of a date field, or a derived field such as a dossier's root area), with log stores grouping by year as before (#4663). Every vault writer (`agenda-sync`, `agenda`, `inbox-sweep`, `inbox-sync`, `tasks-to-dossier`, `task-phases`, `notion-issues-sweep`, `ai-radar`, `dossier-wordcount`) reads a store recursively one level deep, so a dedup no longer misses a row moved into a subfolder, and the folder confinement (#4638) admits a direct subfolder whose name passes the file-name rule (#4670).

**Score:** 2

#### What makes this deploy extra special

A life hub on a markdown vault can move its Agenda, Tasks and Dossiers rows into subfolders without the next unattended sync missing them and writing duplicates; before, a flat read made that move unsafe.

**Score:** 3

#### Pull Request

Vault writers read every store recursively and write into a consumer-declared grouping subfolder

Plugins: dkj-specialists-lifehub

[PR #4672](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4672)

---

### DEPLOY: docs/4667-gift-ideas-per-recipient · 20261201-111429Z

Ian's manual now files a gift idea in a subfolder named after its recipient, exactly as the idea's *for whom* property spells it, so a gift database with several recipients stays readable in the file explorer; an idea for several recipients goes in the first one's folder (#4667). Small-change lane.

**Score:** 1

#### What makes this deploy extra special

A life hub keeping gift ideas in a markdown vault gets them filed per recipient by Ian without carrying the rule in its own vault page.

**Score:** 2

#### Pull Request

Ian files gift ideas in one subfolder per recipient

Plugins: dkj-specialists-lifehub

[PR #4669](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4669)

---

### DEPLOY: feat/4665-asana-mirror-for-marketplace · 20261201-110325Z

Issues in this repo that concern BWJ now get a card on BWJ's Asana board. They carry the new `bwj`
label and are filed through `report-issue`, because `dkj-repo-workflow-bwj` is enabled here for its
ticket chapter alone. A new `Get-AsanaMirrorLabel` seam lets a repo name the label that earns a card
when that label is not its reach label, so `minor` keeps its release-tier meaning here. Every check
that asks "should this issue be on the board?" now reads that seam. `asana-closed-message` reports a
close on the card, and `bwj-label-backstop` adds `bwj` to the issues a pull request closes when that
pull request changes the BWJ extension, and says on the pull request that the card is still owed. In a
public repo the closed message now writes only to a task on the repo's own board, because anybody can
put a task marker in a public issue. The workflow posts once the `ASANA_PAT` secret is set.

**Score:** 3

#### What makes this deploy extra special

A store that answers nothing sees no change: unanswered, the seam falls back to the reach label, the way
it always worked. A repo whose reach label means something else can now mirror a narrower set of issues. A private store
keeps its cross-board links: the board check applies to a public repo alone.

**Score:** 1

#### Pull Request

Mirror BWJ-relevant marketplace issues to Asana

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4671](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4671)

---

### DEPLOY: feat/4663-log-store-year-folders · 20261201-103749Z

On a markdown vault, the lifehub writers now put a log store's rows (the updates store always, and any
store the consumer's facts name as one) into `<store>/<year>/` folders, and every deduplication or
"already in the hub?" read covers the store folder plus its year folders. Existing flat rows stay where
they are. The rule lives once in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md);
[`inbox-sweep`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sweep/SKILL.md) and
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)
point at it (#4663).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a markdown vault sees new Updates land in year folders from the next inbox sweep,
which keeps the file explorer readable; a Bases table over the folder is unaffected.

**Score:** 3

#### Pull Request

Lifehub vault writers put a log store's rows in year folders

Plugins: dkj-specialists-lifehub

[PR #4666](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4666)

---

### DEPLOY: feat/4658-warn-stale-instructions-after-sync · 20261201-101619Z

When `trunk-sync-sessionprep` fast-forwards the trunk at session start and the move changed an always-on
instruction file -- the root `CLAUDE.md`, a file it imports inside the repo, or an unscoped
`.claude/rules/*.md` -- it now adds a `[WARN]` line naming them and saying `/clear` loads the new text.
Until now such a session silently ran on the instructions from before the sync, a dead import included
(`Get-ChangedInstructionFile` in `trunk-sync-lib.ps1`, #4658).

**Score:** 2

#### What makes this deploy extra special

A session that starts on a trunk the sync just moved is told when its rules are out of date, instead of
quietly working without a persona or rule that the update brought in.

**Score:** 3

#### Pull Request

trunk-sync-sessionprep warns when a fast-forward changed instructions the session already read

Plugins: dkj-repo-workflow

[PR #4662](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4662)

---

### DEPLOY: feat/4657-stop-leftover-admin-processes · 20261201-100354Z

The `admin-processes-sessioncheck` hook now stops admin servers and dev-preview watchers that outlived
the run that started them (verdict `orphan` or `stale`), instead of only listing them with a
`Stop-Process` line: one `[OK] stopped N leftover admin process(es), about X MB.` line, and a `[WARN]`
only for one that would not stop. `check-admin-processes.ps1` gains `-Stop`, tidy-machine lane 13 uses
it outside `-DryRun`, and a stop re-checks the pid's identity first and never touches the checking run's
own tree. The admin-process verdict also no longer mistakes a same-named script outside
`apps\admin\pages\`, or a `-Command` that merely names the script, for an admin process (#4657).

**Score:** 2

#### What makes this deploy extra special

Leftover admin processes from older plugin versions or ended runs no longer pile up in memory unseen:
the next session start clears them and says how much it freed.

**Score:** 3

#### Pull Request

admin-processes-sessioncheck stops stale and orphan admin processes instead of only reporting them

Plugins: dkj-repo-workflow

[PR #4661](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4661)

---

### DEPLOY: feat/4656-vault-schema-file · 20261201-094109Z

The lifehub skills and specialists that write into a markdown vault now read that database's schema
file first, where the consumer exports one: they follow each property's description and write a choice
value only if the schema lists it, reporting any other. Without a schema file nothing changes. The rule
is written once in
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md),
beside `settings-lookup.md`, and every vault writer links to it (#4656).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner on a markdown vault who exports their database schemas gets the same guard Notion
gives: no skill writes a select value that is not in the list, so a typo or invented option no longer
lands silently in a card.

**Score:** 3

#### Pull Request

Lifehub vault writers follow a per-database schema file for field rules and choice values

Plugins: dkj-specialists-lifehub

[PR #4660](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4660)

---

### DEPLOY: fix/4654-filled-closeout-receipt · 20261201-093229Z

`ship-pr` no longer prints a close-out template with blanks: it prints the finished receipt line, for
example `Shipped PR #83: merged and folded (closes #81). Session can be cleared.`, under a heading that
says to reply with that line and at most `Filed #<n>.`. The clearance verdict is one of two fixed
phrases, `Session can be cleared.` or `Do not clear: <reason>.` (the merge-queue ending says the latter
where nothing folds the entry). Built in `Write-CloseOutReceipt -Done/-HoldReason` with
`Get-ShipReceiptDone` and `Get-CloseOutVerdict` in `closeout-lib.ps1` (#4654).

**Score:** 2

#### What makes this deploy extra special

Whoever runs the workflow gets a close-out after every shipped PR that is one line naming the PR, the
issues it closed and whether the session can be cleared, instead of a summary they have to read to find
that answer.

**Score:** 3

#### Pull Request

ship-pr prints a filled-in close-out receipt with a fixed clearance verdict

Plugins: dkj-repo-workflow, dkj-specialists-alpha

[PR #4659](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4659)

---

### DEPLOY: feat/asana-dave-todo-sweep · 20261201-091016Z

The BWJ extension gains `asana-dave-todo-sweep`. Run in a store checkout, it works the session's own cards in the shared board's `1. Todo` column from top to bottom. For each card it runs `asana-intake`, files the issue through `report-issue`, moves the card to `2. In Progress` and starts the build when the intake says ready. A visible result is still parked for the owner's eye.

**Score:** 3

#### What makes this deploy extra special

The owner no longer retypes the intake, file and move steps for every card: one command walks the whole column.

**Score:** 3

#### Pull Request

asana-dave-todo-sweep: work the owner's Asana Todo column top to bottom

Plugins: dkj-repo-workflow-bwj

[PR #4655](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4655)

---

### DEPLOY: feat/4618-drop-legacy-team-family-names · 20261130-221922Z

The last step of the team-family rename: the `dkj-subagents` compatibility layer goes now that no registered consumer carries the old names. The scripts recognise one family name again, and the five deprecated stub plugins leave the marketplace.

**Score:** 2

#### What makes this deploy extra special

A repo that still enables a `dkj-subagents-*` plugin no longer gets the stub's rename notice: the id resolves to nothing. Every registered consumer has migrated; a straggler migrates with `sync-roster`'s `migrate-team-family.ps1`, as before.

**Score:** 1

#### Pull Request

Drop the legacy dkj-subagents names and stubs (#4618 step 5)

Plugins: dkj-repo-workflow, dkj-specialists-developers, dkj-specialists-shopify

[PR #4653](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4653)

---

### DEPLOY: fix/4646-migrate-lists-consumer-script-hits · 20261130-212705Z

`migrate-team-family` now lists every line in a consumer's tracked scripts and workflows that still names
a `dkj-subagents-*` id or the old `.claude/specialists` seam path, in either slash form, as
`[REVIEW] file:line`. A consumer finds those leftovers before its gate goes red, not after.

**Score:** 2

#### What makes this deploy extra special

A maintainer migrating a repo sees which of their own scripts still call the old plugin id, a call that
silently finds nothing once only the new plugin is installed.

**Score:** 1

#### Pull Request

migrate-team-family lists a consumer's own scripts that still name an old team id or seam path

Plugins: dkj-specialists-developers

[PR #4651](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4651)

---

### DEPLOY: docs/4618-djcylow-record · 20261130-211419Z

The consumer register names the new plugin ids for djcylow-react, the last consumer on the old names.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A
#### Pull Request

The djcylow-react record follows its migration to the v8.0.0 names (#4618 step 4)

[PR #4652](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4652)

---

### DEPLOY: feat/4645-seam-load-note · 20261130-210251Z

`specialists-init`'s `bootstrap.ps1` now names the seam in Chris's lens load note through the resolved
seam, not a literal ([#4645](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4645)). It prevents
a failure that has not happened yet: the literal went stale in six consumers when the seam moved
(#4618), and a consumer still on `.dkj/dkj-subagents/` got a note naming a file it does not have.
`bootstrap-drift.tests.ps1` pins both seam names.

**Score:** 1

#### What makes this deploy extra special

A consumer bootstrapped on a former-family seam reads a load note that names its real `SPECIALISTS.md`;
nobody notices unless they read that line.

**Score:** 1

#### Pull Request

specialists-init bootstrap: name the seam path in Chris's lens load note through $seam

Plugins: dkj-specialists-developers

[PR #4650](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4650)

---

### DEPLOY: fix/4639-vault-write-rule-older-skills · 20261130-205047Z

The lifehub skills `agenda-sync`, `agenda`, `inbox-sweep` and `ai-radar` now build a vault file from a
calendar title, a mail or a post under the same confinement and escaping rule as the newer vault skills,
instead of a name check that left drive prefixes, streams and unescaped frontmatter open.

**Score:** 2

#### What makes this deploy extra special

N/A -- the hub's owner sees the same files written; only a hostile title is now kept in one value.

**Score:** N/A

#### Pull Request

Point the older lifehub vault-writing skills at the vault-write rule

Plugins: dkj-specialists-lifehub

[PR #4649](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4649)

---

### DEPLOY: feat/4643-move-seam-repoint-links · 20261130-203740Z

`move-seam.ps1` and `migrate-team-family.ps1` now repoint the relative markdown links a seam move breaks,
which until now each consumer repaired by hand after the migration (#4643). A link from outside the seam
into it gets the new folder; a link from inside it out to a sibling under `.claude/` gets the extra climb
and the `.claude/` segment its new depth needs. Lens-to-lens links, links to the repo root, URLs, anchors,
fenced examples and prose are left byte for byte. A `.claude/settings*.json` or `.gitignore` line that
still names the old folder is reported, not rewritten. The shared logic lives in one helper,
`seam-links.ps1`, beside the two scripts.

**Score:** 3

#### What makes this deploy extra special

A maintainer who still has to move a seam no longer finds dead links after the migration, or a red
integrity gate on links into the old folder. Most consumers have already migrated and repaired theirs by
hand, so the reach is narrow.

**Score:** 2

#### Pull Request

move-seam repoints relative links into and out of the moved seam

Plugins: dkj-specialists-developers

[PR #4648](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4648)

---

### DEPLOY: docs/4618-store-records · 20261130-202337Z

The consumer register names the new `dkj-specialists-*` plugin ids for the two BWJ stores.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A
#### Pull Request

Store records follow the migration to dkj-specialists (#4618 step 4)

[PR #4647](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4647)

---

### DEPLOY: docs/4618-consumer-records · 20261130-193811Z

The consumer register names the new `dkj-specialists-*` plugin ids for the six repos that migrated after
v8.0.0, and the etf-tracker record names the marketplace it actually uses.

**Score:** 1

#### What makes this deploy extra special

N/A -- the register is this repo's own bookkeeping; no consumer reads it.

**Score:** N/A

#### Pull Request

Consumer records follow the migration to dkj-specialists (#4618 step 4)

[PR #4644](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4644)

---

