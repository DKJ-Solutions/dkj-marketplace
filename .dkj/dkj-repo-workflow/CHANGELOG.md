# Changelog

## [Unreleased]

**10 / 12 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4958-flat-quest · 20261208-202139Z

In a life hub that declares the flat shape, Quinn now designs a quest as a story whose goals are task
cards linked through `Dossier` ([#4958](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4958)).
The route runs in the order of the story's `Tasks` list, and each goal opens with "Done when:" and keeps
its 15-30 minute steps under `Objectives`. No XP or other game fields are added. Ian's manual places a
quest that way. Hubs on the container tree keep the book/chapter model.

**Score:** 2

#### What makes this deploy extra special

The owner of a flat hub can ask Quinn for a quest again without being given books, chapters and XP
fields their vault has no place for.

**Score:** 3

#### Pull Request

Quinn: a quest in a flat vault is a story whose goals are tasks linked through Dossier

Plugins: dkj-specialists-lifehub

[PR #4959](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4959)

---

### DEPLOY: feat/4955-endpoint-folder-check · 20261208-200830Z

In a life hub with the flat, question-driven shape, `vault-check` now also reports an endpoint folder
whose folder note shows no view of the shared `.base`, and, given the hub's `endpoint snippet`, an
endpoint missing from the CSS snippet that collapses it in the file explorer, or a snippet line that is
no endpoint any more ([#4955](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4955)). A
forgotten line no longer shows up only as an expanded folder of hundreds of notes.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** 1

#### Pull Request

vault-check reports an endpoint folder without its view or its collapse-snippet line

Plugins: dkj-specialists-lifehub

[PR #4960](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4960)

---

### DEPLOY: feat/4952-logbook-time-of-writing · 20261208-195908Z

A logbook entry that a session or skill writes about something happening in that session now carries
the time of writing in its time property (#4952). Ian's manual extends the #4919 rule: there the
session is the source, so its moment counts. An earlier event without a time stays empty, as before.

**Score:** 2

#### What makes this deploy extra special

The owner of a life hub sees a time on every entry a session logs, not just a date. Their logbook
reads in order within a day.

**Score:** 2

#### Pull Request

lifehub: a logbook entry a session or skill writes carries its Time

Plugins: dkj-specialists-lifehub

[PR #4957](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4957)

---

### DEPLOY: docs/4953-endpoint-folder-view · 20261208-194630Z

In a life hub with the flat, question-driven shape, the information architect now shows an endpoint
folder (one whose decision question is *None*) as a Bases view on its folder note, named after the
folder, and keeps it collapsed in Obsidian's file explorer through one CSS snippet listing the endpoint
paths ([#4953](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4953)). A folder of ~90 or ~500
notes stays readable without subfolders, and no file moves, so no link breaks.

**Score:** 2

#### What makes this deploy extra special

A hub owner on the flat shape sees a long endpoint folder as one table instead of a buried explorer
list; a hub on the default container tree sees nothing change.

**Score:** 2

#### Pull Request

An endpoint folder shows its notes as a view on its folder note, collapsed in the explorer

Plugins: dkj-specialists-lifehub

[PR #4956](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4956)

---

### DEPLOY: feat/4951-brainstorm-lands-at-start · 20261208-193050Z

A brainstorm about the owner's own life in a life hub is now placed in the hub at its first round,
before the owner has chosen (#4951). Iris's manual hands the set on for placing at once. Ian's manual
places it as one note holding the set, the shortlist and the open choice, and Onyx links it. Each later
round, and the owner's choice, adds to that same note.

**Score:** 2

#### What makes this deploy extra special

The owner of a life hub no longer loses an undecided brainstorm when the session is cleared. The ideas
are in the vault from the first round, and the note keeps growing until they choose.

**Score:** 3

#### Pull Request

Iris: a life-hub brainstorm lands in the hub at the start

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #4954](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4954)

---

### DEPLOY: feat/4949-flat-shared-rules · 20261208-164959Z

Lifehub skills that read a schema now accept one shared `_rules.md` for a group of folders in a flat,
question-driven hub ([#4949](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4949)): a folder
without its own file uses the nearest one above it that says it covers all its subfolders. Hubs on the
default container tree are unchanged.

**Score:** 2

#### What makes this deploy extra special

A flat hub whose parent folders each carry one schema for all their subfolders no longer has to
duplicate that file per subfolder for the lifehub skills to find it.

**Score:** 2

#### Pull Request

lifehub: in a flat hub, one parent _rules.md may cover all subfolders

Plugins: dkj-specialists-lifehub

[PR #4950](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4950)

---

### DEPLOY: feat/4947-flat-hub-shape · 20261208-153553Z

A life hub can now declare a second layout for its personal folder: flat leaf folders chosen by a decision
question, with no containers, books or archive folders (#4947). Ian's manual describes the shape and which
of its container and book rules stand aside under it. `task-phases`, `tasks-to-dossier`, `agenda-sync`,
`inbox-sync` and `someday-round` each say what they do there. In the flat layout a finished task becomes a
log note, and a phase run changes properties only. A hub that declares nothing keeps the container tree,
unchanged.

**Score:** 3

#### What makes this deploy extra special

The owner of a life hub laid out flat can now set `hub shape: flat` in their skill settings. The daily
task, calendar, inbox and someday runs then stop assuming containers, books and `_archief/`. Without this
they write chapters and archive moves into a hub that has none. A hub that declares nothing sees no
change.

**Score:** 3

#### Pull Request

Lifehub: support a flat, question-driven personal folder

Plugins: dkj-specialists-lifehub

[PR #4948](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4948)

---

### DEPLOY: fix/4941-update-plugins-moves-asana-pin · 20261208-105840Z

Running `update-plugins` in a BWJ store now also moves the store's Asana workflows to the release the
plugins run, and ships that change as a pull request that merges on green. Until now the pin had to be
moved by hand after every release, and it was missed twice, so colleagues on the Asana board read
outdated closed messages ([#4941](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4941)). It only
acts on a clean trunk, leaves a workflow that differs from its template to the maintainer, and
`-SkipScriptsPin` leaves it out.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

update-plugins moves a bwj store's Asana scripts pin and ships it

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4946](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4946)

---

### DEPLOY: fix/4944-target-mirror-label · 20261208-103750Z

A BWJ store session that filed a `bwj` issue here with a plain `gh issue create` was never stopped, so
the issue reached the tracker with no `## Why bwj` section and BWJ's Asana board got no card (#4941). The
two reach-label guards now judge each call against its target repo's label, so that call is refused until
the section is written, and the refusal points at report-issue's card steps.

**Score:** 2

#### What makes this deploy extra special

A store session that files a `bwj` issue on dkj-marketplace is now held to the `## Why bwj` section and
told to make the Asana card. Until now nothing stopped that filing, so the colleague following the label
never got a card.

**Score:** 2

#### Pull Request

Reach-label guards judge the target repo's mirror label, not the session's

Plugins: dkj-repo-workflow-bwj

[PR #4945](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4945)

---

### DEPLOY: feat/4942-session-error-summary · 20261208-101847Z

Session checks now show the person a one-line count of their `[ERROR]` findings
([#4942](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4942)). Until now those lines reached
only the model's session context, so a stale Asana workflow pin was reported at every session start
and still went unseen. The full report stays in the session context. The new line appears only when
there is at least one error, and it comes from the workflow dispatcher and from each standalone
check: the bwj closed-message check, the developers' roster check and the shopify floor check.

**Score:** 3

#### What makes this deploy extra special

A maintainer running these plugins sees, at session start, that a check found something to act on,
without having to ask the session.

**Score:** 3

#### Pull Request

Session checks show the person a one-line [ERROR] summary

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #4943](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4943)

---

### DEPLOY: docs/4938-profile-measured-clause · 20261208-084559Z

The working-profile page no longer calls the `add_repo`-naming preference line unmeasured. It now agrees
with the orchestrator skill: that line was refused three times, and only an in-chat ask from the owner
counts ([#4938](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4938)).

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

working-profile.md: the add_repo-naming preference line is measured, not still to be measured

Plugins: dkj-specialists-alpha

[PR #4940](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4940)

---

### DEPLOY: docs/4937-profile-plugin-prereq · 20261208-082838Z

The working-profile page now says that the claude.ai preference line loading Chris works only once
`dkj-specialists-alpha` is enabled on that account, and gives a fallback sentence to put in the line
itself: attach `DKJ-Solutions/dkj-marketplace` read-only, read and adopt Chris's persona, and say the
specialists are not callable as subagents
([#4937](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4937)).

**Score:** 2

#### What makes this deploy extra special

A chat user whose account lacks the plugin gets a working Chris instead of a preference line naming a
skill that does not exist.

**Score:** 2

#### Pull Request

Working profile: the chat preference line needs dkj-specialists-alpha enabled, and a fallback when it is not

Plugins: dkj-specialists-alpha

[PR #4939](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4939)

---

