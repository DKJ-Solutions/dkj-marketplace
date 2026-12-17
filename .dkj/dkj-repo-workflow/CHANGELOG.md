# Changelog

## [Unreleased]

**16 / 18 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5257-quest-on-subject-page · 20261217-215618Z

In a flat life hub, a quest is no longer a note of its own: it is the state of its subject page.
`Tension` (`tension-1` to `tension-8`) says whether the subject asks something of the owner (5 and up)
or is at rest (4 and below), `Colour` holds its colour, and `Why`, `How` and `Tasks` carry the route.
Reopening a quest raises Tension again and keeps the earlier round in the page's history. On tasks and
events the colour property is now `Colour`. `tasks-to-dossier` never changes Tension or Colour and
reports subject pages at tension 5 or higher with no open task left.

**Score:** 4

#### What makes this deploy extra special

One page per subject: a quest that comes back keeps its first outcome.

**Score:** 3

#### Pull Request

Lifehub: a quest is the state of its subject page (Tension 1-8, Colour)

Plugins: dkj-specialists-lifehub

[PR #5266](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5266)

---

### DEPLOY: docs/5261-event-name-prefix · 20261217-214456Z

In a life hub, `agenda-sync` can give every Agenda row a fixed name prefix per kind (for example `🎂` for
a birthday and `📅` for every other event), named in its settings. The update rule ignores that prefix
when it compares a row with the Google title, so a prefixed row is never renamed back, and a row without
it gets it on the next run.

A hub that wanted a per-folder naming form for its events had to wait on this; it can rename them now.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

agenda-sync: a fixed file-name prefix per kind of event that the update rule keeps

Plugins: dkj-specialists-lifehub

[PR #5265](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5265)

---

### DEPLOY: fix/5263-restore-code-span-backticks · 20261217-213018Z

The lifehub information architect's manual shows the layer folder names `Subjects` and `Mine` as code
again; a PowerShell string had dropped their backticks.

Cosmetic; it prevents a reader taking the folder names for prose words.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Restore the code-span backticks lost in #5259 and #5260

Plugins: dkj-specialists-lifehub

[PR #5264](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5264)

---

### DEPLOY: docs/5258-hidden-reminder-no-dossier · 20261217-211309Z

In a life hub, a hidden recurring reminder (an event marked `Hidden: true`, such as an hourly exercise
nudge) no longer needs a subject page: Ian and `agenda-sync` leave its `Dossier` empty and put its
explanation in the event itself, so no fake chapter is created for a daily nudge.

**Score:** 2

#### What makes this deploy extra special

No subject page exists only to satisfy a required field.

**Score:** 2

#### Pull Request

A hidden recurring reminder needs no Dossier page

Plugins: dkj-specialists-lifehub

[PR #5262](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5262)

---

### DEPLOY: docs/5256-owner-layer-first-person · 20261217-205556Z

In a life hub, a page in the owner's own layer is now named in the first person, in the hub's language:
*My <topic>* (*Mijn <topic>* in a Dutch hub), always, instead of *<Owner>'s <topic>*; a relation with a
person is *My relationship with <name>*. The layer's folder name is read from the hub's settings or rules,
no longer hard-coded as `Subjects`. The old name stays as an alias.

**Score:** 3

#### What makes this deploy extra special

The owner reads their own layer as their own chapters.

**Score:** 2

#### Pull Request

A page in the owner's own layer is named in the first person: My <topic>

Plugins: dkj-specialists-lifehub

[PR #5260](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5260)

---

### DEPLOY: docs/5254-subjects-page-written-as-chapter · 20261217-204339Z

In a life hub, a page in the owner's Subjects layer is now written as a chapter of the owner's biography,
not as an encyclopedia article: the same layout, with a lead that says what the topic is in the owner's
life, a chapter-or-passage test for whether a part gets its own page, and a Subtitle like the line under a
chapter title. The `Wiki` form keeps its name, the library keeps the encyclopedic form, and existing pages
move along when they are next edited.

**Score:** 3

#### What makes this deploy extra special

A page's structure now agrees with its biography-chapter name.

**Score:** 2

#### Pull Request

A Subjects page is written as a chapter of the owner's biography

Plugins: dkj-specialists-lifehub

[PR #5259](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5259)

---

### DEPLOY: docs/5251-file-name-shows-folder · 20261217-200900Z

Ian's manual now carries the rule that a note's file name shows which folder it is in: each folder
names its own naming form in its `_rules.md`, a new folder's form is checked against the others before
it takes notes, and a note whose name fits another folder's form is misplaced or misnamed (#5251).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees Ian ask for a naming form when he creates a folder, and flag a note whose name
belongs to another folder.

**Score:** 3

#### Pull Request

Ian: a note's file name shows which folder it is in

Plugins: dkj-specialists-lifehub

[PR #5255](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5255)

---

### DEPLOY: docs/5250-thesis-in-library-tree · 20261217-195354Z

In a flat life hub, a Thesis page now lives in the library tree's `Theses/` folder instead of a
subjects folder of its own: a research report answers a question that stands without the owner, so it
is knowledge. The library decision question asks for the form first, and the report's `Parent` points
at the owner's chapter page it concerns. Ian's and Auden's manuals both carry it (#5250, moving #5234).

**Score:** 2

#### What makes this deploy extra special

A hub owner who keeps theses under Subjects sees Ian and Auden place new reports in the library
instead, so their own folder has to move once (the consumer that asked already moved it).

**Score:** 3

#### Pull Request

Ian and Auden: a Thesis page lives in the library tree, not under Subjects

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5253](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5253)

---

### DEPLOY: docs/5249-library-page-wikipedia-form · 20261217-193655Z

Ian's manual now carries a five-point form test for a page in a life hub's reference library: one
thing under its own name, a lead that says what it is, neutral and without the owner, no how-to, and
content of its own. Wikipedia's notability bar is left out, so a person, a product or a book still
belongs there. A page that fails changes or moves, like a subject page that fails the encyclopedia
test (#5249).

**Score:** 2

#### What makes this deploy extra special

A hub owner sees Ian stop filing research reports, how-tos and empty stubs into the library once they
take the release; until then their own rules page carries the test.

**Score:** 3

#### Pull Request

Ian: a library page has the form of a Wikipedia page, without notability

Plugins: dkj-specialists-lifehub

[PR #5252](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5252)

---

### DEPLOY: docs/5245-subjects-page-biography-chapter · 20261217-145459Z

In a life hub, a page in the owner's Subjects layer is now named like a chapter of the owner's biography,
with the owner in the name (*<Owner>'s money*, *<Owner> as <role>*), its old name kept as an alias. It
replaces the lemma rule of #5057, while a title-style name stays on the quest and an existing chapter still
merges. A chapter past the split threshold becomes a hub page with member pages linked through `Parent`
and `Children`.

**Score:** 3

#### What makes this deploy extra special

A page's name now says which layer of the hub it lives in.

**Score:** 2

#### Pull Request

A page in Subjects is named as a chapter of the owner's biography

Plugins: dkj-specialists-lifehub

[PR #5248](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5248)

---

### DEPLOY: docs/5244-person-profile-plus-chapter · 20261217-143950Z

In a life hub, a person now has a profile in the knowledge layer with only what holds without the owner,
and their meaning to the owner (ring, contact, how they met, gifts, quotes) lives in a chapter of the
owner's biography in Subjects, such as *<Owner>'s friends*, with a table of the people in it. Ian's manual
replaces the one-place rule of #4755 and #4819 with this split.

**Score:** 3

#### What makes this deploy extra special

A hub's file names now tell which layer a person's note belongs to.

**Score:** 2

#### Pull Request

A person is a profile in the knowledge layer plus a biography chapter in the owner's layer

Plugins: dkj-specialists-lifehub

[PR #5247](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5247)

---

### DEPLOY: fix/5243-anatomy-note-path · 20261217-143029Z

The Specialist-anatomie page under Plugins > dkj-specialists read its vault note at `dave/Dossiers/`, a folder
the lifehub vault no longer has, so it showed "could not be read" on every machine. It now reads
`claude/plugins/Specialist-anatomie.md`, and its footer names that same path from one constant.

**Score:** 2

#### What makes this deploy extra special

A page that only ever showed a warning shows its text again.

**Score:** 2

#### Pull Request

Specialist anatomy page reads a vault path that no longer exists

[PR #5246](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5246)

---

### DEPLOY: docs/5241-subject-page-names-the-thing · 20261217-105645Z

Ian's manual now says a page in the owner's own part of a life hub names what the owner has, not the
bare brand (#5241): "Netflix subscription" or "GitHub account", never "Netflix", with the old bare
name kept as an alias and no disambiguation in parentheses. A subject that also exists apart from the
owner gets two linked pages: the subject itself under its bare name in the library's handbook, and
*owner's subject* in Subjects.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose personal pages carry bare brand names now has the librarian name them by what
the owner holds there, so links and search say at a glance whether a page is about the company or the
owner's account. Noticed when such a page is next placed or renamed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a page in Subjects about the owner's account names the thing, not the bare brand

Plugins: dkj-specialists-lifehub

[PR #5242](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5242)

---

### DEPLOY: docs/5236-task-phases-period-token · 20261217-104142Z

`task-phases` now moves a quarter or month in a recurring card's title along with its interval (#5236).
Where the hub's settings name period tokens (a quarter pattern such as `Q<n>`, a month list such as
`JAN … DEC`), the copy of `… Q1 2027` becomes `… Q2 2027` and the copy of `… DEC 2026` becomes
`… JAN 2027`, read from the new deadline. Without the setting only a year moves, as before.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who names monthly or quarterly cards by their period gets copies with the next period
in the title, instead of a duplicate title or the wrong month, once they add the setting.
**Score:** 2

#### Pull Request

task-phases: a copy's title moves its quarter or month along with the interval

Plugins: dkj-specialists-lifehub

[PR #5240](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5240)

---

### DEPLOY: docs/5235-article-or-section-test · 20261217-103545Z

Ian's manual now tests a subject page in a life hub against Wikipedia (#5235): would this subject get
its own article, or a section in the article about its `Parent`? An incident, a part or a step of a
subject is a section, a name shaped *X of Y* is the signal, a page that is really a section is merged
into its `Parent` with its old name kept as an alias, and a list of sources becomes separate notes in
the hub's references store.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose subjects have split into episode pages ("Purchase of the server") gets one page
per subject again, the next time the librarian places or tidies one.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a Wiki page in Subjects passes the article-or-section test

Plugins: dkj-specialists-lifehub

[PR #5239](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5239)

---

### DEPLOY: docs/5234-thesis-folder · 20261217-101143Z

In a flat life hub a `Thesis` page now lives in a subjects folder of its own (`Theses` by default,
named in the hub's subjects rules), apart from the wiki pages (#5234). The subjects decision question
asks for the form first, by content rather than name; a thesis is named after what was researched,
never with a date, keeps its research question in its aliases, and points at its lemma through
`Parent`. Ian's and Auden's manuals carry it.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who keeps research reports among the subjects gets them in their own folder, named
and linked to the subject page they are about, the next time a report is placed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a Thesis page lives in its own Subjects folder, Theses

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5238](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5238)

---

### DEPLOY: docs/5233-subject-page-no-date · 20261217-095254Z

Ian's manual now says a subject page in a life hub carries no date in its name (#5233): no year,
month or period, so "Own server", never "Own server 2026". What happened in a given year goes in the
page's history section, and renaming a dated page onto an existing lemma merges the two, with the old
name kept as an alias. Log and plans notes may still carry a date. Quinn's manual points at the rule.
**Score:** 2

#### What makes this deploy extra special

A life-hub user whose subject pages drift into dated names now has the librarian name them by the
subject alone and fold the dated ones into it. Noticed when such a page is next placed or renamed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a page in Subjects carries no date in its name

Plugins: dkj-specialists-lifehub

[PR #5237](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5237)

---

### DEPLOY: feat/5229-vault-check-folder-note-class · 20261217-090115Z

`vault-check` can now report a folder note that lacks the hub's `folder-note` class (#5229), the
rule Ian's manual gained in #5216: pass `-FolderNoteClass folder-note` and every folder note whose
`cssclasses` does not hold it is named as `folder-note-class-missing: <note>`. Without the parameter
nothing changes. A small, opt-in addition to an existing check.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who hides the property list on folder notes can now find the ones that still show it,
by adding one parameter to the check they already run. Noticed only by someone who goes looking.
**Score:** 2

#### Pull Request

vault-check: report a folder note without the folder-note class

Plugins: dkj-specialists-lifehub

[PR #5232](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5232)

---

