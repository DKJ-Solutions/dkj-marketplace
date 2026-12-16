# Changelog

## [Unreleased]

**21 / 21 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5222-recurring-copy-before-log-move · 20261216-233115Z

In a life hub of the flat shape, a recurring task card no longer loses its next occurrence when
[`tasks-to-dossier`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/tasks-to-dossier/SKILL.md)
runs before [`task-phases`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/task-phases/SKILL.md).
A finished recurring card now stays in the Tasks folder, untouched and named in the report, until its open
copy exists, and `task-phases` copies only from a finished card in the Tasks store, never from a log note
whose `Date` and `Type` were already rewritten. The two scheduled tasks start together after a wake-up, so
their order was never fixed ([#5222](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5222)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's yearly and monthly tasks come back on the right date, whichever of the two morning runs starts first.

**Score:** 3

#### Pull Request

lifehub: a recurring card moves to the log only once its next copy exists

Plugins: dkj-specialists-lifehub

[PR #5231](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5231)

---

### DEPLOY: feat/5225-task-card-title-is-instruction · 20261216-231531Z

A life hub's task card now reads as an instruction (#5225): its title starts with the verb as an
infinitive (`Indienen BTW-aangifte Q4 2026`), and its body opens with one `**Opdracht:**` line saying
what to do and, where known, when it is done, with the context below. Ian's manual carries the rule,
`inbox-sync` writes cards that way, and `task-phases`' yearly copy keeps the verb-first title and moves
only the year.

**Score:** 3

#### What makes this deploy extra special

A life hub's owner sees every new task row begin with what to do, and a card written from mail opens
on the instruction instead of the mail's context.

**Score:** 3

#### Pull Request

lifehub: a task card's title starts with the verb and its body opens with the instruction

Plugins: dkj-specialists-lifehub

[PR #5227](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5227)

---

### DEPLOY: docs/5216-folder-note-cssclass · 20261216-225903Z

Ian's manual in [`dkj-specialists-lifehub`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says that **a new folder note carries `folder-note` in its `cssclasses`**, written by Ian or any skill
that creates one, so the hub's CSS snippet can hide the property list there. A folder-notes plugin marks a
folder note only in the file explorer, so without the class in its own frontmatter the note shows the list
again ([#5216](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5216)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's new folder notes open on their content, without a property list at the top.

**Score:** 2

#### Pull Request

Ian's manual: a new folder note carries cssclasses: folder-note

Plugins: dkj-specialists-lifehub

[PR #5230](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5230)

---

### DEPLOY: fix/5226-task-card-type-only-where-schema-has-it · 20261216-223740Z

A life hub's task card carries a `Type` only where the hub's Tasks schema has that field (#5226).
`log-mental-block` no longer hard-codes the type `Reminder` on its follow-up card, `inbox-sync` and
`inbox-sweep` write the type from their settings only where the schema has it, and `task-phases`'
yearly copy drops a property the schema no longer names, so a hub that renames or removes its task
types gets no cards that `vault-check` reports as outside the pick list.

**Score:** 3

#### What makes this deploy extra special

A hub that dropped the task `Type` stops getting follow-up cards with a stale `Reminder` value.

**Score:** 2

#### Pull Request

lifehub: a task card carries a Type only where the Tasks schema has one

Plugins: dkj-specialists-lifehub

[PR #5228](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5228)

---

### DEPLOY: feat/5218-task-phases-recurrence-intervals · 20261216-222341Z

A life hub's [`task-phases`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/task-phases/SKILL.md)
now continues weekly, monthly and quarterly series too, not only yearly ones. Where the settings map a
recurrence value to an interval (`Maandelijks` = +1 month, say), a finished card holding it gets one open
copy at its next occurrence, with the same duplicate check and reset as the yearly copy. A value the
settings map no interval for is left alone, as before, so a hub that adds nothing sees no change
([#5218](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5218)).

**Score:** 3

#### What makes this deploy extra special

A monthly or quarterly task in a vault hub no longer silently stops repeating once it is ticked off: one settings line per interval keeps the series going.

**Score:** 3

#### Pull Request

task-phases: copy a finished card by its recurrence interval, not only yearly

Plugins: dkj-specialists-lifehub

[PR #5224](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5224)

---

### DEPLOY: docs/5214-folder-note-subtitle-only-where-shown · 20261216-221730Z

Ian's manual: a folder note carries `Subtitle` and `Summary` only where something shows them (#5214),
a column in a `.base` view or the folder's `##` heading on the page above. A folder note nobody's view
reads, such as the task and event folders of a plans area, gets neither, so no Summary goes stale
unseen.

**Score:** 2

#### What makes this deploy extra special

A life hub can drop the two fields from folder notes no view shows, and Ian stops writing them there.

**Score:** 2

#### Pull Request

Ian's manual: a folder note carries Subtitle and Summary only where something shows them

Plugins: dkj-specialists-lifehub

[PR #5223](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5223)

---

### DEPLOY: docs/5217-endpoint-folder-note-title-then-table · 20261216-221045Z

In a flat life hub, Ian now writes an endpoint folder's note as its title followed directly by its table:
no `## Decision question` heading saying only "None.", and no introduction above the table. What explains
the folder goes in its `_rules.md` or on the folder note above it. A decision-question heading stays on
folder notes that have subfolders to choose between
([#5217](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5217),
[#5215](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5215)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who opens an endpoint folder sees its table at once, instead of scrolling past a heading that said nothing.

**Score:** 2

#### Pull Request

Ian's manual: an endpoint folder note shows its table right under its title

Plugins: dkj-specialists-lifehub

[PR #5221](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5221)

---

### DEPLOY: docs/5213-base-table-pages-wide · 20261216-215932Z

Ian's manual in [`dkj-specialists-lifehub`](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says that **every page that embeds a table from a base is wide**: a folder note, a dossier or a list
page carrying `![[<name>.base#<view>]]` or a `base` code block gets the hub's wide class in its
`cssclasses` frontmatter. The width is set in frontmatter, never derived by CSS from what renders, since a
`:has(.bases-embed)` rule made a page change width while scrolling
([#5213](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5213)).

**Score:** 2

#### What makes this deploy extra special

A hub owner gets every new page with a table laid out full width, without having to widen it by hand.

**Score:** 2

#### Pull Request

Ian's manual: every page that embeds a base table is wide

Plugins: dkj-specialists-lifehub

[PR #5220](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5220)

---

### DEPLOY: feat/5210-optional-wie-column · 20261216-215237Z

`agenda-sync` and `agenda` let a life hub drop the Wie column (#5210). A hub whose Agenda links the
person in the person field (#4820) can say in **Instellingen agenda-sync** that it keeps no Wie: the
sync then writes none, and `agenda` treats a row with an empty person field as the owner's instead of
looking it up by Wie. Without that line nothing changes.

**Score:** 2

#### What makes this deploy extra special

A hub that already dropped Wie and bridged it in its own settings can remove that bridge once it takes
this release.

**Score:** 2

#### Pull Request

agenda-sync, agenda: let a hub drop the Wie column once the person field carries it

Plugins: dkj-specialists-lifehub

[PR #5219](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5219)

---

### DEPLOY: feat/5208-agenda-sync-todo-to-tasks · 20261216-195804Z

[`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md) can
now put a Google reminder to act in the hub's Tasks store instead of the Agenda. Where the settings say
**to-do in Tasks**, an event the #5205 test marks as a to-do links or updates the open task card that
already plans it (by Google ID, or by title), writes nothing when that work is already done, and
otherwise creates a new card. An existing Agenda row stays where it stands, and a hub that names
nothing keeps #5205's behaviour ([#5208](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5208)).

**Score:** 2

#### What makes this deploy extra special

A hub owner who plans to-dos in Google Calendar no longer finds the same work twice, once in the calendar and once on the task board.

**Score:** 3

#### Pull Request

agenda-sync: put a Google reminder to act in Tasks, not in Calendar/Events

Plugins: dkj-specialists-lifehub

[PR #5212](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5212)

---

### DEPLOY: feat/5206-plans-note-tension · 20261216-153032Z

A life hub can now give **every** plans note its story's colour, not only a quest. Where the settings name
a **colour property** (`Tension`, say), [`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md)
and [`inbox-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sync/SKILL.md)
write it empty on a new row or card, so it shows up as incomplete until the owner picks one; a birthday
gets none. A task placed on a quest's route copies the quest's colour, in Ian's and Quinn's manuals. No
writer ever invents a colour, and a hub that names no colour property is unchanged
([#5206](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5206)).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees at a glance which of their tasks and appointments still lack the "why" colour, and a task on a quest gets its colour for free.

**Score:** 2

#### Pull Request

lifehub: every plans note carries Tension; a task on a quest's route inherits it

Plugins: dkj-specialists-lifehub

[PR #5211](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5211)

---

### DEPLOY: feat/5205-agenda-sync-event-type · 20261216-145717Z

[`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md) can
now give each new calendar row a type. Where a life hub's settings name a **type property**, a new row
gets one test: *does it happen even if the owner does nothing?* Yes is an appointment (or a deadline,
for a hard last date that comes anyway), no is a to-do, and under doubt an appointment. The values come
from the Agenda's schema where it lists them. An existing row keeps its type, and a hub that names
nothing gets no type, unchanged ([#5205](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5205)).

**Score:** 2

#### What makes this deploy extra special

A hub owner can now tell the to-dos they parked in Google Calendar apart from real appointments in the calendar view.

**Score:** 2

#### Pull Request

agenda-sync: set Type on a new Events row by 'does it happen if the owner does nothing?'

Plugins: dkj-specialists-lifehub

[PR #5209](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5209)

---

### DEPLOY: feat/5204-quest-type-story-kind · 20261216-144953Z

In a flat life hub, a quest's `Type` is now its story kind, chosen top to bottom from the short list in
the vault's Quests schema (`<Quests>/_rules.md`, first fit wins), never `Quest` on every quest. Ian's
manual adds the general rule behind it: a core field filled on every note must still tell a folder's
notes apart, or it is left out of that folder's schema
([Quinn's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-35-manual.md),
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[#5204](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5204)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's quest list can now be sorted and filtered by what kind of story each quest is.

**Score:** 2

#### Pull Request

Quinn/Ian: a quest's Type is a story kind from the vault's Quests schema

Plugins: dkj-specialists-lifehub

[PR #5207](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5207)

---

### DEPLOY: feat/5202-recurrence-text-property · 20261216-142301Z

A life hub can now give its calendar rows and its task cards one shared "does this come back?" property.
Where the settings of [`agenda-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/SKILL.md)
name a **recurrence property** (a text property and its value for yearly, plus optional values for
monthly, quarterly and weekly), `agenda-sync` writes that value from the event's RRULE instead of
ticking the `Jaarlijks` checkbox, and `agenda` reads it to tell a yearly row. `task-phases` takes the
same optional setting for its yearly copy. A hub that names nothing keeps the checkbox, unchanged.

**Score:** 2

#### What makes this deploy extra special

Before this, a vault hub could not use one recurrence property for calendar rows and task cards: Obsidian
gives a property name one type, and the skills needed a checkbox. Hubs that adopt it switch over in their
settings, with no fixed date.

**Score:** 2

#### Pull Request

lifehub: agenda, agenda-sync and task-phases may read the yearly flag from a text recurrence property

Plugins: dkj-specialists-lifehub

[PR #5203](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5203)

---

### DEPLOY: docs/5197-logbook-type-ladder · 20261216-133802Z

Every Logbook note now carries a `Type`, chosen top to bottom on a decision ladder where the first yes wins: decision, conversation, document, action, state, observation, each the hub schema's own value. A finished task is an action, a moment an observation, a payslip or purchase a document. Ian's manual states the rule, and the Logbook Stop hook, `tasks-to-dossier`, `log-mental-block`, `inbox-sweep` and `obsidian-issues-sweep` fill it ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), [#5197](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5197)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's log table no longer shows the same kind of log under different types, or a kind without one.

**Score:** 2

#### Pull Request

lifehub: Type required on every Logbook note, chosen with a decision ladder

Plugins: dkj-specialists-lifehub

[PR #5200](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5200)

---

### DEPLOY: docs/5195-log-about-never-log · 20261216-132010Z

A Logbook note's `About` now lists only the subject it is about, never another log: a solution, correction or follow-up links the earlier log in its body and carries the same subject in `About`, so both logs show up under that subject's `## Log` trail. Ian's manual states it as *A log is never the subject of a log*, and the Logbook Stop hook and the skills that write a follow-up log (`inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `tasks-to-dossier`) follow it ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), [#5195](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5195)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's follow-up logs no longer drop out of a subject's trail by hanging on the earlier log instead.

**Score:** 2

#### Pull Request

lifehub: a log never links another log in About

Plugins: dkj-specialists-lifehub

[PR #5199](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5199)

---

### DEPLOY: docs/5196-drop-logbook-action · 20261216-114051Z

The life hub's Logbook writers no longer fill an `Action` property; `Event source` stays, and a log
that already carries an `Action` value keeps it (#5196, reverting that part of #5192).

**Score:** 2

#### What makes this deploy extra special

A hub owner who dropped the `Action` column no longer sees skills write a field the schema lacks.

**Score:** 2

#### Pull Request

Drop the Logbook field Action again

Plugins: dkj-specialists-lifehub

[PR #5201](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5201)

---

### DEPLOY: docs/5194-logbook-carrier · 20261216-111949Z

The life hub's Logbook property that records what brought a log into the hub is now the carrier
property (`Carrier` by default, formerly `Origin`), in Ian's manual and every skill that writes a
Logbook note; the values are unchanged (#5194).

**Score:** 2

#### What makes this deploy extra special

A hub still on `Origin` renames the property once and keeps its values; new logs then fill `Carrier`.

**Score:** 2

#### Pull Request

Logbook field Origin is renamed Carrier

Plugins: dkj-specialists-lifehub

[PR #5198](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5198)

---

### DEPLOY: docs/5192-logbook-action-event-source · 20261216-103119Z

The life hub's Logbook writers (Ian, `inbox-sweep`, `inbox-sync`, `obsidian-issues-sweep`,
`tasks-to-dossier`, `log-mental-block`) now fill the `Action` and `Event source` properties where a
hub's Logbook schema names them, each from that schema's own choice list (#5192).

**Score:** 3

#### What makes this deploy extra special

A hub owner who added the two fields sees them filled in every new log a skill writes, instead of empty.

**Score:** 3

#### Pull Request

Logbook notes carry Action and Event source

Plugins: dkj-specialists-lifehub

[PR #5193](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5193)

---

### DEPLOY: fix/5190-readable-error-summary · 20261215-215908Z

The session-start error summary now names errors that share one finding once. When eight consumer checkouts were behind the same release, the line listed eight near-identical phrases, each cut off inside its plugin list before it said what was wrong. It now reads `machine record is on v8.15.0, source on v8.16.0 (8x: djcylow-react, dkj-etf-tracker, dkj-lifehub, +5 more)`. An error shaped `<subject>: <finding>` is keyed on its finding, the subject is shortened to its repo name, and the remedy of an `(auto-repair)` error is left out because the session carries it out. An error that needs the person is never grouped with one that does not.

**Score:** 2

#### What makes this deploy extra special

Every consumer sees this line at session start, and the most common case (all checkouts behind one release) was the unreadable one. It now says in one phrase what is wrong and where.

**Score:** 3

#### Pull Request

Group session-start errors that share one finding into one readable phrase

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #5191](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5191)

---

### DEPLOY: fix/5186-hub-decisions-not-now · 20261215-213134Z

`obsidian-issues-sweep-decisions` now writes a dated **Not now** line below a hub issue's question, skips
that issue on the next pass until something moves, and on a second Not-now asks what the issue really
waits on and re-parks it under that label or waits-on link, the hub's half of #5185
([`obsidian-issues-sweep-decisions`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep-decisions/SKILL.md), [#5186](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5186)).

**Score:** 3

#### What makes this deploy extra special

An owner who answers the hub's open questions is no longer asked again about one they already deferred,
and a question deferred twice moves to what it actually waits on.

**Score:** 3

#### Pull Request

obsidian-issues-sweep-decisions records a Not-now and re-parks a repeated one

Plugins: dkj-specialists-lifehub

[PR #5189](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5189)

---

