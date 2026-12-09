# Changelog

## [Unreleased]

**15 / 20 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4990-log-note-location · 20261209-150640Z

Every lifehub writer of a log note now fills a `Location` property with the log subfolder the note
lands in (`Logbook` for a Logbook entry, `Transactions` for a bank-import transaction), where the hub's
log folder has that property. A note moved into the log folder or between its subfolders takes its new
folder's value in the same step. A hub without the property is untouched.

A life hub whose log table shows `Location` as a real property gets it written by every skill and by the Stop hook, instead of a session filling it in afterwards.
**Score:** 2

#### What makes this deploy extra special

N/A
**Score:** N/A

#### Pull Request

lifehub: every log note carries a Location property naming its folder

Plugins: dkj-specialists-lifehub

[PR #5000](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5000)

---

### DEPLOY: fix/4997-summary-no-structure · 20261209-144912Z

Ian's manual no longer contradicts itself on a folder note's `Summary`: the folder-note passage used to
ask it to say how the folder is organised, while the logbook section forbids any inventory. It now says
the `Summary` names what the reader finds there, and that structure belongs in the folder's `_rules.md`
([#4997](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4997)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner whose Ian writes folder summaries gets one rule instead of two that disagree, so a
summary stops listing "one note per item" or "a folder per year" once they take this version.

**Score:** 2

#### Pull Request

Ian's manual: a folder note's Summary names what the reader finds, not how the folder is organised

Plugins: dkj-specialists-lifehub

[PR #4999](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4999)

---

### DEPLOY: feat/4996-hub-sweep-act-session-parks · 20261209-144324Z

`obsidian-issues-sweep` now knows two more parking labels for a hub issue: *waiting on the owner's act*
(`awaiting-action-dev` by default) and *waiting on a dedicated session* (`awaiting-session-dev`). The
sweep skips an issue carrying either and lists it once in the report; it sets the act label itself when
it leaves a decided issue open because the next step is the owner's, and never takes either label off.
Both names come from the hub's settings; a hub without a labels property is unchanged
([#4996](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4996)).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose hub issues wait on their own act or on a session with them sees that as a label,
as on GitHub, instead of a dated status line the sweep cannot read back.

**Score:** 2

#### Pull Request

obsidian-issues-sweep parks a hub issue under awaiting-action-dev and awaiting-session-dev too

Plugins: dkj-specialists-lifehub

[PR #4998](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4998)

---

### DEPLOY: feat/4988-logbook-event-date · 20261209-141749Z

Every lifehub writer of a Logbook entry now fills `Event date` (when it happened, `YYYY-MM-DDTHH:mm:ss`,
or the day alone when the time cannot be known) and `Received at` (when it reached the vault, never
empty: it falls back to the Event date value) instead of `Date`, `Time` and `Created`. A hub on
the old shape keeps working through its own schema names until it migrates, and the other stores keep
their own properties.

A life hub that has migrated its Logbook to the two datetime properties gets entries written in that shape by every skill and by the Stop hook, instead of a session converting them afterwards.
**Score:** 3

#### What makes this deploy extra special

N/A
**Score:** N/A

#### Pull Request

lifehub: a logbook entry carries Event date and Received at instead of Date, Time and Created

Plugins: dkj-specialists-lifehub

[PR #4995](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4995)

---

### DEPLOY: feat/4989-vault-check-about-aware · 20261209-140149Z

`vault-check` now checks Logbook notes in the `About` shape from
[#4986](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4986): only `About` counts as the
subject, an `About` link to a folder note, a `.base`, a `_rules.md` or nothing is reported
(`logbook-about-not-note`), a leftover `Dossier`, `Issue` or `Person` is reported (`logbook-retired`),
and the issue check reads `About` links into the Issues folder. `-SubjectProperty` and `-IssueProperty`
are gone; `-AboutProperty` and `-RetiredProperty` replace them (#4989).

A hub that runs `vault-check` on its Logbook sees findings on entries still in the old shape, which is
what the manual already asks for since #4986. A call passing the removed parameters now fails.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

lifehub vault-check: make the Logbook checks About-aware

Plugins: dkj-specialists-lifehub

[PR #4993](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4993)

---

### DEPLOY: feat/4992-hub-issue-logbook-table · 20261209-134826Z

In a markdown-vault life hub, a hub issue note now ends with the same Logbook `base` table a story
carries, listing every log note whose `About` links the issue. Whoever later adds a line to the issue
(a status, a question, a decision, the closing line) writes it above that table, so it stays last
([#4992](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4992)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner opening a hub issue sees when it was found and when it was solved right on the issue,
instead of hunting the log for notes that point at it.

**Score:** 2

#### Pull Request

lifehub: a hub issue shows its Logbook notes in an embedded table at the bottom

Plugins: dkj-specialists-lifehub

[PR #4994](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4994)

---

### DEPLOY: feat/4986-logbook-about-property · 20261209-132405Z

The lifehub team now writes a Logbook entry's subject in one property, `About`, instead of `Dossier`,
`Issue` or `Person`: Ian's manual, every skill that writes or moves a Logbook entry, the shared
hub-issue rule in the lifehub subagents and the Logbook Stop hook. `About` is required, never empty, and
links only a note (never a folder-note, `.base` or `_rules.md`); a hub issue is linked there too. Tasks
and other databases keep their own `Dossier`. `vault-check` still reads the older fields until #4989.

**Score:** 1

#### What makes this deploy extra special

A life-hub owner whose vault moved to `About` stops getting new entries in the old properties, which
their own vault check then had to convert. A hub that has not migrated gets `About` on new entries and
should add it to its Logbook schema.

**Score:** 4

#### Pull Request

lifehub: a Logbook entry links its subject in one property, About

Plugins: dkj-specialists-lifehub

[PR #4991](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4991)

---

### DEPLOY: feat/4985-logbook-origin · 20261209-125333Z

A life hub's logbook entry now says who wrote it: Ian's manual adds an origin property (`Origin` by
default, its choice list in the hub's schema), filled at write time, and `inbox-sync`, `inbox-sweep`,
`tasks-to-dossier`, `log-mental-block` and `obsidian-issues-sweep` each write their own name into it
([#4985](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4985)).

**Score:** 2

#### What makes this deploy extra special

The owner of a life hub sees in each new logbook entry whether a session, an import or a named skill
wrote it, once their hub's schema carries the property.

**Score:** 2

#### Pull Request

lifehub: a logbook entry records who wrote it (Origin)

Plugins: dkj-specialists-lifehub

[PR #4987](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4987)

---

### DEPLOY: feat/4966-logbook-problem-hook · 20261209-124700Z

A new kind of hook in this tree: the first `type: prompt` entry, which every hooks.json walker already tolerated, now pinned in `hook-stdin-guard.tests.ps1` (#4966).

**Score:** 2

#### What makes this deploy extra special

A life hub that enables `dkj-specialists-lifehub` gets a Stop hook: when a session's reply states a problem that affects the owner, or reports one solved, and names no Logbook note for it, a small-model check sends the session back to write the note first. A problem note and its solution note are linked to each other, and Ian's manual carries the rule. A problem with the notes app or the vault itself is filed as a hub issue first, and both notes hang on that issue instead of a dossier. Each turn pays one small-model check. A hub that carried its own copy of this hook as a bridge drops it once it takes this version (#4966).

**Score:** 3

#### Pull Request

lifehub: log a found problem and its solution as a Logbook pair (Stop prompt hook)

Plugins: dkj-specialists-lifehub

[PR #4973](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4973)

---

### DEPLOY: feat/4982-task-card-logbook-entry · 20261209-115727Z

Ian's manual and `inbox-sync` now write one Logbook entry (an action Update, *task added: \<card title\>*) whenever a task card is created, its subject the card in the strong-links field, so the hub's timeline keeps the moment a task was added after the card is done and moved (#4982).

**Score:** 2

#### What makes this deploy extra special

A life hub's owner sees every added task as a permanent row in their Logbook, where before it vanished from the timeline the moment the card was finished.

**Score:** 3
#### Pull Request

lifehub: creating a task card writes a Logbook entry

Plugins: dkj-specialists-lifehub

[PR #4984](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4984)

---

### DEPLOY: feat/4980-logbook-subject-field · 20261209-113343Z

Ian's manual now states that every Logbook note (Update) names its subject in a relation field
(Dossier, Person, Issue, Story, Supplier, the strong links or Folder), and the three skills that write
Logbook notes (`tasks-to-dossier`, `log-mental-block`, `inbox-sweep`) say which one they set (#4980).

**Score:** 2

#### What makes this deploy extra special

A life hub's owner can now run `vault-check` with `-LogbookFolder` to list every Logbook note without a
subject, which drops out of every story's Logbook table, plus an `Issue` link that does not land on an
issue note and a subject-less note that links an issue only in its body.

**Score:** 3

#### Pull Request

lifehub: every Logbook writer sets its subject field, and vault-check reports one without

Plugins: dkj-specialists-lifehub

[PR #4983](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4983)

---

### DEPLOY: fix/4979-closed-message-source-templates · 20261209-111209Z

In this repo, `closed-message-sessioncheck` now compares the workflows against the tree's own templates
instead of the installed release's, so a template fix merged since the last cut no longer raises an
`[ERROR]` on every session start whose remedy would revert it (#4979). It reaches sessions here from
the next release on.

**Score:** 2

#### What makes this deploy extra special

N/A -- a consumer holds no plugin tree, so it reads the installed templates exactly as before.

**Score:** N/A

#### Pull Request

closed-message-sessioncheck: compare against the tree's templates in the source repo

Plugins: dkj-repo-workflow-bwj

[PR #4981](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4981)

---

### DEPLOY: feat/4975-hub-issue-logbook-notes · 20261209-105421Z

In a life hub, opening a hub issue now writes an observation note in the Logbook that links the issue,
and closing it writes an action note linking the same issue; neither carries a Dossier, so they stay
out of every dossier's Logbook table
([#4975](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4975)). Ian's manual holds the
rule, the shared hub-tracker block points at it in every lifehub subagent, and `obsidian-issues-sweep`
and the unattended routines' finding page write the notes.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner's Logbook now shows when a problem with the hub was seen and when it was solved,
instead of hub repairs leaving no line in the timeline.

**Score:** 2

#### Pull Request

lifehub: opening a hub issue writes a Logbook note with an Issue link, closing it writes an action note

Plugins: dkj-specialists-lifehub

[PR #4978](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4978)

---

### DEPLOY: feat/4974-logbook-time-seconds · 20261209-103329Z

A life hub's Logbook Update now carries its time of day as local `HH:MM:SS`, so the date and time
columns read together as a full timestamp; an older `HH:MM` value stays valid and a view pads it with
`:00` ([#4974](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4974)). Ian's manual and the
`inbox-sweep` skill prescribe the new format; the agenda's own time property is unchanged.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner reads each Logbook event at the second it happened, and nothing they logged before
has to change.

**Score:** 2

#### Pull Request

lifehub: a Logbook note's Time is HH:MM:SS (local), older HH:MM stays valid

Plugins: dkj-specialists-lifehub

[PR #4976](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4976)

---

### DEPLOY: feat/4969-dossier-logbook-base-block · 20261209-100440Z

In a markdown-vault life hub, a story page now shows its Logbook as a table in a `base` code block,
listing every log note that links to it with when, name and kind, newest first. It no longer keeps a
`Logbook` list property beside it. Every table view a specialist creates carries `limit: 100`
([#4969](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4969)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees each story's log as a dated, sortable table that fills itself, instead of a bare
list of names someone has to keep in sync.

**Score:** 2

#### Pull Request

lifehub: a dossier shows its Logbook as an embedded base table, and every table view carries limit: 100

Plugins: dkj-specialists-lifehub

[PR #4972](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4972)

---

### DEPLOY: fix/4968-closed-message-edit-trigger · 20261209-100012Z

The Asana closed message now goes out when an Asana task is linked to an already closed issue, even
where the issue's text mentioned `asana-task:` before, or an earlier edit added an empty marker. Until
now either case left the message silent with no signal
([#4968](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4968)). The edit is judged by
the same marker parser the script uses, in a job that holds no secret.

**Score:** 2

#### What makes this deploy extra special

In a store repo that takes the new template, a requester whose task was linked to a closed issue
after the fact now hears that it closed, instead of hearing nothing.

**Score:** 2

#### Pull Request

asana-closed-message: an edit passes only when a real Asana marker newly resolves

Plugins: dkj-repo-workflow-bwj

[PR #4971](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4971)

---

### DEPLOY: feat/4967-logbook-time-never-empty · 20261209-094742Z

In a life hub, a new Logbook (Update) entry now always carries its time: the event's own time, or
for an untimed or whole-day event the moment it was observed, and only where nothing earlier shows, the
moment of writing ([#4967](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4967), revising
#4962's empty-when-untimed rule). `Created` still records when the entry was written.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees a time on every new log entry instead of a blank one for whole-day or untimed
events.

**Score:** 2

#### Pull Request

lifehub: a new Logbook note's Time is never empty

Plugins: dkj-specialists-lifehub

[PR #4970](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4970)

---

### DEPLOY: feat/4962-logbook-created · 20261209-092503Z

Ian's manual and `inbox-sweep` now keep when a logbook entry happened apart from when it was written,
revising #4952.

**Score:** 2

#### What makes this deploy extra special

A life hub's logbook no longer shows a moment that never existed: the time property holds only the
event's own time (or stays empty), and a new created property (`Created` by default) holds when a
session or skill wrote the entry, as `"YYYY-MM-DD HH:mm:ss"`. Add the property to your updates store's
schema to have it filled; entries from before stay empty.

**Score:** 3

#### Pull Request

lifehub: a logbook entry keeps when it happened apart from when it was written

Plugins: dkj-specialists-lifehub

[PR #4965](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4965)

---

### DEPLOY: fix/asana-closed-message-template · 20261209-090821Z

This repo's own `asana-closed-message` workflow was still pinned to `c9fa022`, the pre-v8.0.0 commit #4665 took ahead of a release, and it lacked the `ISSUE_ASSIGNEES` line from #4664. So the Asana task of a closed `bwj` issue got the older message, which credits only the token owner, and the session check reported an `[ERROR]` at every start. It now matches the v8.10.0 template, pinned to that release's commit.

**Score:** 2

#### What makes this deploy extra special

N/A: this is the workflow file of this repo alone, and no consumer takes it.

**Score:** N/A

#### Pull Request

Bring asana-closed-message.yml back to the v8.10.0 template

[PR #4964](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4964)

---

### DEPLOY: fix/4961-identity-per-folder-fix · 20261209-085413Z

The split-identity session check no longer says the claim step writes the wrong account (it has claimed by
the commit identity since #1315), and it no longer offers only machine-wide fixes.

**Score:** 2

#### What makes this deploy extra special

A machine working in two GitHub accounts at once can now end the `git-identity-sessioncheck` error
without breaking the other account's sessions: the report prints a per-repo `GH_CONFIG_DIR` (set in
`.claude/settings.local.json`) for `gh`, and a repo-local `user.name` or a global
`[includeIf "gitdir:<folder>/"]` block for git, instead of `gh auth login` and a global `user.name`.

**Score:** 3

#### Pull Request

git-identity check: per-folder fixes for a machine working in two GitHub accounts

Plugins: dkj-repo-workflow

[PR #4963](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4963)

---

