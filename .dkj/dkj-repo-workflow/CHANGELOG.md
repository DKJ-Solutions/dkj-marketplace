# Changelog

## [Unreleased]

**14 / 15 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5031-encyclopedia-test · 20261210-163757Z

Ian now asks, before placing or keeping a note among a hub's dossiers, whether it can be written as an
encyclopedia article in the #5020 layout. A no means the note is rewritten until it can, or moves to
where its form fits (a log, a collection list, an idea store); a subject note that fails the test is
never kept as it is
([manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[#5031](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5031)).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner sees fewer dossiers that are only a title and a code block, or a chapter title that
means nothing outside its book: Ian rewrites them or moves them out of the subjects.

**Score:** 2

#### Pull Request

Ian's manual: the encyclopedia-article test decides whether a note belongs among the subjects

Plugins: dkj-specialists-lifehub

[PR #5032](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5032)

---

### DEPLOY: feat/5029-shelve-long-parks · 20261210-160030Z

A sweep's step 1 (`claim-issue.ps1 -Candidates`) now names a park that has waited on another party for
more than six days as `shelve`, with the line that closes it as not planned while keeping its
`awaiting-*` label, so a long wait no longer fills the open list. A shelved issue whose wait has cleared
reads `reopen`, judged exactly as an open park's `stale-park`
([`candidates.md`](../../plugins/dkj-repo-workflow/skills/github-issues-sweep/candidates.md#a-long-wait----shelve-and-reopen),
[#5029](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5029)).

**Score:** 2

#### What makes this deploy extra special

A repo owner running `github-issues-sweep` sees issues stuck on a client, an external event or another
repo leave the open list after six days, and come back by themselves when an answerable wait clears.

**Score:** 2

#### Pull Request

github-issues-sweep: shelve a park older than 6 days as not planned, and reopen it when the wait clears

Plugins: dkj-repo-workflow

[PR #5030](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5030)

---

### DEPLOY: feat/5023-skip-run-after-wake · 20261210-144410Z

A life hub's scheduled routines (`agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`,
`ai-radar`) now skip their turn when the computer booted or woke less than 15 minutes ago, writing
nothing, so a run can no longer act on a vault the sync service has not brought up to date
([`fresh-wake.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/fresh-wake.md),
[#5023](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5023)).

**Score:** 3

#### What makes this deploy extra special

A hub owner with more than one computer stops getting duplicate cards and merged state pages after a
machine wakes from a long sleep; a hub on one computer sees its first run after a wake move to the next
turn.

**Score:** 3

#### Pull Request

dkj-specialists-lifehub: a scheduled hub run skips its turn when the computer woke less than 15 minutes ago

Plugins: dkj-specialists-lifehub

[PR #5026](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5026)

---

### DEPLOY: fix/5021-dossier-event-list-rule · 20261210-143534Z

Ian's manual no longer contradicts itself on a dossier's shape: the old rule that a dossier body is a
dated event list (#4394) is retired in favour of the encyclopedia layout (#5020), and what still stood
of it is kept, so extensive material still goes to the long-form folder with a one-sentence conclusion
and a link, and the History prose is still written super compact
([#5021](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5021)).

**Score:** 2

#### What makes this deploy extra special

A hub owner whose Ian wrote dossiers as dated lists sees new writes follow the article layout instead,
which they only notice once somebody points it out.

**Score:** 2

#### Pull Request

Ian's manual: narrow the #4394 event-list rule to the encyclopedia layout

Plugins: dkj-specialists-lifehub

[PR #5025](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5025)

---

### DEPLOY: feat/5020-dossier-encyclopedia-layout · 20261210-135516Z

Ian's manual (lifehub team, specialist 04-03) now lays a dossier out like an encyclopedia article:
the name as h1, a one-paragraph lead in neutral third person, the table of contents, the body sections
(a History section for a story), See also with a clause per link, and the edit history (the trail
lines) last. It has no infobox, no footnotes and no Update links in the prose. The table of contents
moves to just under the lead, and the running narrative no longer links an Update per event.

**Score:** 2

#### What makes this deploy extra special

A hub owner gets every dossier in one recognisable shape, and the timeline, connections block and
history prose stop repeating each other. A writer who linked Updates in the narrative stops doing so.
The consumer's local bridge in its dossier schema can go once this release lands.

**Score:** 3

#### Pull Request

Ian's manual: a dossier is laid out like an encyclopedia article

Plugins: dkj-specialists-lifehub

[PR #5022](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5022)

---

### DEPLOY: feat/5017-dossier-table-of-contents · 20261210-114209Z

Ian's manual (lifehub team, specialist 04-03) now asks that a dossier with two or more `##` headings
carries a table of contents directly under its h1: an `[!abstract]+` callout (expanded, foldable) with
a same-note heading link per heading, `###` indented, updated whenever a heading changes. A dossier
with zero or one heading carries none.

**Score:** 2

#### What makes this deploy extra special

A hub owner opening a long dossier sees what it holds at the top of the page instead of scrolling
first. The consumer's local bridge in its dossier schema can go once this release lands.

**Score:** 3

#### Pull Request

Ian's manual: a dossier with two or more headings carries a table of contents

Plugins: dkj-specialists-lifehub

[PR #5019](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5019)

---

### DEPLOY: feat/5016-dossier-running-narrative · 20261210-112823Z

Ian's manual (lifehub team, specialist 04-03) now asks that after a Logbook Update the dossier body's
narrative section is rewritten as a running story: how it started, what changed and why, where it
stands now, with each event linking the Update it comes from. The Summary stays the back cover (#4867)
and lasting facts keep their own sections; the page is recounted with `dossier-wordcount` afterwards.

**Score:** 2

#### What makes this deploy extra special

A hub owner who writes Updates sees their dossier pages read as a story that keeps pace with the
timeline, instead of a static description with a list underneath. The consumer's local bridge in its
`Logbook/_rules.md` can go once this release lands.

**Score:** 3

#### Pull Request

Ian's manual: after an Update, rewrite the dossier body as a running narrative

Plugins: dkj-specialists-lifehub

[PR #5018](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5018)

---

### DEPLOY: feat/5014-status-carries-outcome · 20261210-110304Z

`obsidian-issues-sweep` can close an issue with a status that carries the outcome and no reason
property (#5014): the settings name one closed value per outcome (`Closed value fixed`, `Closed value
not planned`, `Closed value duplicate`), and the sweep writes only the status. Whether an issue is open
is read as its status equalling the open value, so any number of closed values works.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who wants the status to read `Open`, `Done` or `Not planned`, the way GitHub shows it,
drops the reason property from the sweep's settings and names a closed value per outcome instead.

**Score:** 2

#### Pull Request

obsidian-issues-sweep: close with a status that carries the outcome

Plugins: dkj-specialists-lifehub

[PR #5015](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5015)

---

### DEPLOY: feat/5012-issue-and-report-language · 20261210-104329Z

`obsidian-issues-sweep` and `obsidian-issues-sweep-decisions` now read two languages from their
settings: an issue language for everything written into an issue (closing lines, questions, decision
lines) and a report language for the chat report and the decision menu. A settings note that names
only `Language` keeps working, since it stands in for whichever of the two is missing (#5012).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who keeps the hub's issues in English while working in another language adds
`Issue language` and `Report language` to the sweep's settings note, and the report comes out in their
own language again.

**Score:** 2

#### Pull Request

obsidian-issues-sweep: separate the language of the issues from the language of the report

Plugins: dkj-specialists-lifehub

[PR #5013](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5013)

---

### DEPLOY: feat/5009-hub-issue-name-no-number · 20261210-101948Z

In a vault hub, a new issue's file name no longer starts with its number: the default pattern is
`<title>.md`, and the number lives in the `Number` and `id` properties (#5009). `obsidian-issues-sweep`
takes the next number from the number property, never from a file name, and appends the id where a
title is already taken in its year folder.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner reads issue titles without a number in front in the Issues base, which already shows
the id and sorts on the number. A hub that keeps the old pattern in its settings keeps working.

**Score:** 2

#### Pull Request

lifehub: a vault hub issue's file name drops its number in front

Plugins: dkj-specialists-lifehub

[PR #5011](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5011)

---

### DEPLOY: feat/5008-logbook-name-no-date · 20261210-095843Z

A Logbook note's file name no longer begins with its date: it is what happened, and the date lives only
in `Event date`; where the name is already taken in its year folder, the day goes at the end (#5008,
reversing #4782). Ian, `tasks-to-dossier`, `inbox-sweep`, `log-mental-block` and the Logbook Stop hook
name new notes this way. Transaction notes keep the date in front.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner reads the subject first in the log base's name column, which already sorts on
`Event date`. A hub with dated names renames them with `vault-move` so the links follow.

**Score:** 2

#### Pull Request

lifehub: a Logbook note's file name drops its date in front

Plugins: dkj-specialists-lifehub

[PR #5010](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5010)

---

### DEPLOY: feat/5006-logbook-trail-line · 20261210-093420Z

A Logbook entry now leaves a dated trail line in every note of its `About`, under `## Logbook`, newest
first (`- <date> · <Type> · <what happened> ([[<log>|log]])`). This replaces the embedded `base` table
on story pages and hub issues (#5006). Ian and every skill that writes a log write the line in the same
turn. A note with no logs carries no `## Logbook` heading, and the line stays when its log is removed.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner's notes keep their own record of what changed them and when, even after a log is moved
or deleted. Hubs that still carry the `base` block keep it until they backfill the lines.

**Score:** 3

#### Pull Request

lifehub: a log leaves a dated trail line in its dossier, replacing the embedded Logbook table

Plugins: dkj-specialists-lifehub

[PR #5007](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5007)

---

### DEPLOY: fix/5001-pin-branch-without-pr · 20261210-091109Z

`update-plugins` step 2b no longer assumes that an existing Asana scripts-pin branch has an open PR. It
asks GitHub first (#5001). An open PR is still skipped, now by number. A branch with no PR, or with a
PR closed unmerged, now fails the run and names how to finish it, where it used to be skipped as
"likely still open" while the pin stayed behind under a clean receipt.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose earlier `update-plugins` run stopped halfway is now told to finish the pin
branch, rather than having the pin silently stay a release behind.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch without a PR is reported as parked, not in flight

Plugins: dkj-repo-workflow

[PR #5005](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5005)

---

### DEPLOY: fix/5003-gh-login-insecure-storage · 20261210-085420Z

`git-identity-sessioncheck`'s first way out of a gh/git account mismatch now says
`gh auth login --insecure-storage` under the per-folder `GH_CONFIG_DIR`, and why: a plain login put
the token in the OS keyring, whose active-account key every gh config folder shares, so following the
advice switched the whole machine to the other account (#5003), the failure #4961 set out to avoid.

**Score:** 2

#### What makes this deploy extra special

A maintainer who works in two GitHub accounts on one machine and follows the session check's advice
no longer logs every other session on that machine into the wrong account.

**Score:** 3

#### Pull Request

git-identity-sessioncheck option 1: log in with --insecure-storage

Plugins: dkj-repo-workflow

[PR #5004](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5004)

---

### DEPLOY: fix/asana-scripts-pin-8-11-0 · 20261209-154547Z

The Asana workflows check the shared scripts out at v8.11.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.11.0

[PR #5002](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5002)

---

