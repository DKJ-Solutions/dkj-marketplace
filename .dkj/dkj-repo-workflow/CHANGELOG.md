# Changelog

## [Unreleased]

**19 / 26 minor entries** <!-- pending-tally -->

### DEPLOY: docs/4931-yearly-book-title · 20261207-215954Z

Lifehub: a yearly book keeps a real book title, and the year is added at its end, never in its place: *Keeping my salary in check 2026*, never *Employer 2026*. `task-phases` titles the next year's book the same way. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4931).

**Score:** 2

#### What makes this deploy extra special

A yearly book in a life hub still says what the owner wants, instead of only naming a subject and a year.

**Score:** 2

#### Pull Request

Lifehub: a yearly book keeps a real book title, the year is added to it

Plugins: dkj-specialists-lifehub

[PR #4936](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4936)

---

### DEPLOY: feat/4929-moment-story · 20261207-213805Z

Lifehub: a Moment can now link the story it fell in through an optional `Story` property, which `log-mental-block` fills only when the owner names the story, so a story page can show its key scenes.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees a story's turning points on the story's own page instead of searching the Moments store for them.

**Score:** 2

#### Pull Request

A Moment links the story it fell in (optional Story property)

Plugins: dkj-specialists-lifehub

[PR #4934](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4934)

---

### DEPLOY: feat/4930-card-quest · 20261207-210841Z

Lifehub: a task card in a book with assignments now links the assignment it hangs off through a `Quest` property, and a card no longer counts as the book's last assignment, so a card standing after the final assignment cannot make a quest read as unfinished.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner running a questline sees which assignment each task card serves, and the quest finishes when its last assignment does.

**Score:** 2

#### Pull Request

A task card in a questline links its quest (Quest), and cards never count as the last quest

Plugins: dkj-specialists-lifehub

[PR #4935](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4935)

---

### DEPLOY: feat/4928-book-previous · 20261207-204026Z

Lifehub: a book that continues a series (a sequel, or next year's book of cyclic work) now links its previous part through a `Previous` property, and the next part is derived from the back-reference. `task-phases` sets it when it creates next year's book.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner can walk a series of yearly books from one to the next instead of finding them side by side with no link.

**Score:** 2

#### Pull Request

A book in a series links its previous part (Previous)

Plugins: dkj-specialists-lifehub

[PR #4933](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4933)

---

### DEPLOY: feat/4920-story-page-logbook · 20261207-203520Z

Lifehub: in a vault, every story page now embeds its own Logbook (the updates rows whose Dossier points at it, newest first), and an Update's Dossier always names the story it belongs to, never a ledger row or folder where the thing is kept, so a new log row shows on the story the owner works in.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner sees a new payslip, mail or event at the top of the story it belongs to, instead of only in the logbook's own views.

**Score:** 3

#### Pull Request

Every story page embeds its own Logbook, and a log row points Dossier at the story

Plugins: dkj-specialists-lifehub

[PR #4924](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4924)

---

### DEPLOY: feat/4927-story-people · 20261207-191511Z

Lifehub: a story page now carries a `People` property listing the people who take part in it. A person there is no longer also in the strong or weak links, a chapter inherits its book's People, and every People page embeds a view of the stories that person appears in.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner can see at a glance who takes part in a story, and a person's page lists every story they are in.

**Score:** 2

#### Pull Request

A story carries the people in it as a People property

Plugins: dkj-specialists-lifehub

[PR #4932](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4932)

---

### DEPLOY: docs/4925-story-title-want · 20261207-164436Z

Lifehub: a story's title now states what the protagonist wants, the goal rather than the problem (*A PC that just starts*, not *The PC that won't start in the morning*), so it is obvious which story a new note belongs to. A story on the Avoid side names what is there once the irritation is gone, the battles under Mind keep a title that records what is happening, and the need goes in Reflection, not the title. Existing titles change only when Ian touches the story anyway, keeping the old name as an alias. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4925).

**Score:** 3

#### What makes this deploy extra special

Placing a note in a life hub gets easier: a story title phrased as the goal tells at a glance which story the note belongs to.

**Score:** 2

#### Pull Request

Lifehub: a story's title states what the protagonist wants

Plugins: dkj-specialists-lifehub

[PR #4926](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4926)

---

### DEPLOY: docs/4919-logbook-time · 20261207-162913Z

Lifehub: an Update (a logbook row) now carries the time of day whenever its source has one: a mail's sent time, a calendar event's start or the moment the owner names, written as local `"HH:MM"` in the store's time property beside the date. A source without a time leaves it out. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), and `inbox-sweep` fills it from the mail (#4919).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner reads when something happened, not just on which day.

**Score:** 2

#### Pull Request

Lifehub: a logbook row carries the time of day whenever its source has one

Plugins: dkj-specialists-lifehub

[PR #4923](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4923)

---

### DEPLOY: feat/4918-gift-store-optional · 20261207-161342Z

Lifehub: the gift-ideas store is now optional. Where a hub's settings name none, Ian files a gift idea as a chapter of the book for that person and occasion under the gifts container, and gives a new person page no gifts section, so it never embeds a store that does not exist.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who keeps gift ideas as chapters of a per-year gifts book no longer gets a dead gifts embed on every new person page.

**Score:** 2

#### Pull Request

Ian's gift-ideas store and gifts section become optional

Plugins: dkj-specialists-lifehub

[PR #4922](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4922)

---

### DEPLOY: docs/4917-yearly-book · 20261207-155727Z

Lifehub: a book for cyclic work (monthly, quarterly, yearly) now carries the year in its title, one book per year, taken from the `Date` of its chapters. After the year's last chapter the book takes its outcome colour and is archived, and the next year starts a new book beside it under the same container; a one-off story carries no year, even when its end is unknown. `task-phases` puts a yearly card's copy in the book of its new year, creating that book where needed. The rule is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4917).

**Score:** 3

#### What makes this deploy extra special

A recurring book in a life hub now ends every year with an outcome colour worth looking back on, instead of growing forever until the folder limit flags it.

**Score:** 2

#### Pull Request

Lifehub: a book for cyclic work carries the year in its title

Plugins: dkj-specialists-lifehub

[PR #4921](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4921)

---

### DEPLOY: docs/4913-card-beside-container · 20261207-153727Z

Lifehub: a task card is now always a chapter of a book (Container › Book › Chapter), never directly under a container and never beside a page outside the dossier store. A card that fits no open story gets a new book under the right container, and a card at a database's folder note becomes a chapter of a book under that database rather than going into a topic subfolder (#4908). The tasks store keeps no area folders. A card carries its book's emotion, and the check reports a card without `Book`. The change is in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) and in `inbox-sync`, `task-phases`, `someday-round` and `tasks-to-dossier` (#4913).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner finds every task card as a chapter in a story, with its emotion and colour, instead of loose under containers or in a second tree of area folders.

**Score:** 3

#### Pull Request

Lifehub: a task card is always a chapter of a book

Plugins: dkj-specialists-lifehub

[PR #4916](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4916)

---

### DEPLOY: fix/asana-header-on-behalf-of · 20261207-132833Z

The first line of every Asana comment the `asana-closed-message` workflow posts now names the issue's assignees as *"— Claude Code automation 🤖 by <name>"* instead of *"— Claude Code automation 🤖, for <name>"*. Read on a colleague's task, *for* said the message was addressed to that developer, while it is posted on the developer's behalf, for the person who requested the task. Only the wording changes: the mention, the mapping and the header without an assignee stay as they were (#4664).

**Score:** 2

#### What makes this deploy extra special

A store's colleagues read the closed, on-hold and reopened messages on their own Asana tasks, and no longer read them as meant for the developer who did the work.

**Score:** 2

#### Pull Request

Asana closed-message header reads 'by <assignee>' instead of 'for <assignee>'

Plugins: dkj-repo-workflow-bwj

[PR #4915](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4915)

---

### DEPLOY: docs/4911-asana-intake-build-offer · 20261207-130848Z

`asana-intake`: when the intake files an issue and judges the ticket ready, its receipt now ends with one line offering to claim and build that issue, so the build that usually follows an intake is not dropped; it stays an offer, and there is none when the ticket is not ready or nothing needs building (#4911).

**Score:** 2

#### What makes this deploy extra special

A store maintainer who runs an intake is offered the build in the same turn instead of having to ask for it.

**Score:** 2

#### Pull Request

asana-intake offers to build a ready issue at the end of its receipt

Plugins: dkj-repo-workflow-bwj

[PR #4914](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4914)

---

### DEPLOY: docs/4910-bundling-folder-base-blocks · 20261207-125515Z

Lifehub: a folder that only bundles databases now shows each one through a `base` code block in its folder note, with the same formulas and columns in every block, and keeps no `.base` of its own; a new database under it gets a new heading with its own block, and the parent page's `Containers` table is a code block too. This replaces the container `.base` of #4863 in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) (#4910).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner's file explorer loses the duplicate `.base` row beside each bundling folder note.

**Score:** 2

#### Pull Request

Bundling folder shows its databases through base code blocks

Plugins: dkj-specialists-lifehub

[PR #4912](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4912)

---

### DEPLOY: feat/4908-database-card-topic-folder · 20261207-121814Z

Lifehub: a task card whose first Dossier is the folder note of a database that holds rows now goes in a
topic subfolder of that database (`<database folder>/<topic>/<card>.md`) instead of the Tasks area folder,
in Ian's manual, `inbox-sync` and `task-phases` (#4908).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner sees new cards for a database page land beside that database, where they look for them.

**Score:** 3

#### Pull Request

lifehub: a card at a database folder-note goes in a topic subfolder of that database

Plugins: dkj-specialists-lifehub

[PR #4909](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4909)

---

### DEPLOY: fix/4904-quinn-subagent-vocabulary · 20261207-113810Z

Quinn, dispatched as a subagent, now designs in the same words as his manual: a quest is the end goal, its steps are assignments with objectives, and a grouping label is a stage, so a design no longer calls each step a quest (#4904).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Quinn's subagent def speaks the quest, assignment and objective vocabulary

Plugins: dkj-specialists-lifehub

[PR #4907](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4907)

---

### DEPLOY: docs/4902-card-is-a-chapter · 20261207-112913Z

In a life hub that keeps stories as books, a task card that belongs to a story now becomes a chapter of that story's book, with no emotion of its own, and stays there once finished; only cards without a story go to the Tasks folder of their life area (#4902). This replaces the emotion gate of #4897 in [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) and in `inbox-sync`, `task-phases`, `tasks-to-dossier` and `someday-round`.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Lifehub: a task card at a story is a chapter of its book

Plugins: dkj-specialists-lifehub

[PR #4906](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4906)

---

### DEPLOY: docs/4900-questline-is-a-book · 20261207-111123Z

[Quinn](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-35-manual.md) now designs a quest as a book in the hub's own dossier database, with each assignment a chapter of that book in route order, instead of a quest database of its own (#4900). A finished quest goes to the archive like any finished story.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Quinn: a questline is a story's chapters, not its own database

Plugins: dkj-specialists-lifehub

[PR #4905](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4905)

---

### DEPLOY: docs/4897-card-in-motivation-needs-emotion · 20261207-105806Z

In a life hub whose story store has an emotion field, a task card now sits beside its story only once the owner has given it its own Emotion (start); every other card goes to the Tasks folder of its life area, so chores stop landing among the stories (#4897). [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) states the rule, and `inbox-sync`, `task-phases` and `tasks-to-dossier` read and place cards that way.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

lifehub: a task card stays beside its story only with its own Emotion (start)

Plugins: dkj-specialists-lifehub

[PR #4903](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4903)

---

### DEPLOY: docs/4896-logged-card-to-archive · 20261207-104439Z

[`tasks-to-dossier`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/tasks-to-dossier/SKILL.md) now moves a finished card out of its dossier's folder once it has logged it, into the Tasks archive per year named in the hub's settings, so finished cards no longer pile up among the stories (#4896). [Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) states the same rule.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

tasks-to-dossier: a logged card moves to the Tasks archive

Plugins: dkj-specialists-lifehub

[PR #4901](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4901)

---

### DEPLOY: docs/4895-story-folder-note · 20261207-102923Z

[Ian](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) now places a story that has subpages or task cards as the folder note of its own folder, so the file explorer shows it as one row instead of a folder and a file with the same name (#4895). A story is a book whose subpages are chapters one level deep; a chapter that needs chapters, or a sequel, becomes a book of its own beside it.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian: a story with chapters or cards is the folder note of its own folder

Plugins: dkj-specialists-lifehub

[PR #4899](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4899)

---

### DEPLOY: docs/4892-large-folder-keeps-table · 20261207-101135Z

[Ian](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) no longer holds open the case of a folder with hundreds of rows (#4892). Where a folder's direct children run past about 30 content rows, its folder note keeps a view of its own instead of a heading per row, and the page above shows that folder as its heading and Subtitle only, or a short view at most, so the full table still appears on one page.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Ian: a folder note over many rows keeps a table of its own

Plugins: dkj-specialists-lifehub

[PR #4898](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4898)

---

### DEPLOY: docs/4890-folder-note-children-headings · 20261207-084220Z

Ian's manual now forbids a folder note from repeating the table the page above already shows for its
folder ([#4890](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4890)). Under its h1 it lists
its children instead: one `##` heading per child in the folder's order, one line under each (its
`Subtitle`), `Children` naming the same, and a child whose `Parent` is inside the folder as `###`. A
database folder note under a bundling folder and a container of content follow it rather than embedding
a table. Year folders with hundreds of rows keep their table until the owner decides
([#4892](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4892)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who clicks one level deeper now gets the children listed as headings, instead of the
same table a second time.

**Score:** 2

#### Pull Request

Ian: a folder-note never repeats the parent's table; it lists children as headings

Plugins: dkj-specialists-lifehub

[PR #4894](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4894)

---

### DEPLOY: docs/4888-quinn-reward-fits-quest · 20261207-083908Z

Quinn's manual now asks that a quest's real-life reward fits what the quest was about and, where it
can, equips the next quest (after "ten recipes", a cookbook for recipe eleven onward), still sized to
the XP; a generic treat unrelated to the quest is no reward design. His value labels (size, difficulty,
level) follow the hub's own tone rules, so no fantasy icons where the hub asks for plain names
([#4888](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4888)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner asking Quinn for quest rewards now gets loot that belongs to the quest and feeds the
next one, labelled in the hub's own register, instead of generic treats and fantasy icons.

**Score:** 2

#### Pull Request

Quinn: a quest reward fits the quest and equips the next one

Plugins: dkj-specialists-lifehub

[PR #4893](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4893)

---

### DEPLOY: docs/4889-quest-assignments-objectives · 20261207-082521Z

Quinn's manual now fixes the vocabulary of a questline at three levels: a **quest** and a **questline**
are one thing (the end goal), made of **assignments** (the steps, one row each, carrying Done when, XP,
Reward, Difficulty, Status and Order), and an assignment in progress has **objectives** (15 to 30 minute
checklist items) ([#4889](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4889)). A quest is
finished when its last assignment is done, with no status field of its own, and moves out of view with
its folder into `_archief/`; finished assignments in a running quest stay visible.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who works a big project with Quinn gets one fixed set of words (quest, assignment,
objective) instead of "quest" for a step and "questline" for the whole, and a finished quest leaves view
instead of crowding the list.

**Score:** 2

#### Pull Request

Quinn: quest = questline, made of assignments with objectives

Plugins: dkj-specialists-lifehub

[PR #4891](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4891)

---

### DEPLOY: docs/4886-folder-choice-values-english · 20261207-075052Z

Ian's manual now names the one exception to "choice-list values keep the hub's language": a field
whose values are folders (it decides the subfolder a page lives in) holds English values, for the
whole list, because each value is a container name and the two rules otherwise left a half-migrated
vault ([#4886](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4886)). Renaming such a value
moves the folder and folder note, the field on every page, the schema's choice list, every `.base`
view or filter and every skill layout setting that names it, in one move.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner whose vault splits a folder by a choice field (people by relationship, references by
domain, agenda by recurrence and month) now gets English folder values from Ian, and a rename that
moves everything at once instead of a half-migrated tree.

**Score:** 2

#### Pull Request

Ian's manual: a choice list whose values are folders is English

Plugins: dkj-specialists-lifehub

[PR #4887](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4887)

---

