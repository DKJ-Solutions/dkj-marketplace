# Changelog

## [Unreleased]

**17 / 25 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5337-vault-log-links-only-issue · 20261220-140244Z

A life hub's log about the vault itself (a rename round, a property made uniform, a structure change)
now links only its hub issue in `About`, never the notes the round touched, so dossiers keep a trail
that tells their subject's story rather than the vault's upkeep. A log that changes what a note says
keeps that note in `About` as before. The rule is in Ian's manual, and `obsidian-mine-audit` reads the
chapter trail the same way.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

dkj-specialists-lifehub: a log about the vault itself links only its issue

Plugins: dkj-specialists-lifehub

[PR #5341](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5341)

---

### DEPLOY: fix/5336-task-phases-copy-logbook-entry · 20261220-134515Z

`task-phases` now writes a *task added* Logbook entry for each recurring copy it creates, where the hub
keeps an updates store, with carrier `task-phases` and a trail line in the copy, as Ian's manual already
required of every skill that creates a card (#5336). Its hard limits name the write.

**Score:** 2

#### What makes this deploy extra special

A life hub owner's yearly, monthly and other recurring copies now show up on the Logbook timeline like
every other new card, so the issues sweep no longer has to add the entry by hand. Where the carrier
property has a choice list, `task-phases` may need adding to it.

**Score:** 2

#### Pull Request

task-phases: a recurring copy writes its task-added Logbook entry

Plugins: dkj-specialists-lifehub

[PR #5340](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5340)

---

### DEPLOY: fix/5335-dead-writer-pid-held · 20261220-133928Z

Inside this repo only: a flaky assert in a required CI shard that blocked `merge-when-green` once
(#5335). The fix is test-only and does not reach a consumer.

**Score:** 1

#### What makes this deploy extra special

N/A -- a test fixture; nothing a user of the plugins sees changes.

**Score:** N/A

#### Pull Request

run-progress tests: hold the dead writer's handle so its pid cannot be reused mid-assert

[PR #5339](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5339)

---

### DEPLOY: feat/5332-one-need-per-chapter-name · 20261220-132818Z

A life hub's chapter rules now say which need a chapter name may carry: the `obsidian-mine-audit` rubric
names Maslow's five needs (physiological, safety, belonging, esteem, self-actualisation) with example
nouns, so a page that serves two needs splits into one page per need. The place the owner lives (a town,
an address, a home) joins the replaceable things a chapter name never carries, in the skill and in Ian's
manual.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

dkj-specialists-lifehub: a chapter's name carries exactly one Maslow need

Plugins: dkj-specialists-lifehub

[PR #5338](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5338)

---

### DEPLOY: feat/5333-obsidian-mine-audit · 20261219-234054Z

A life hub's own-life folder gets one owner for its chapter rules: the new `obsidian-mine-audit` skill
checks a proposed name, a written page or the whole folder for the prefix, a date, a replaceable word,
exactly one need, the page shape and contents, a Wiki link, and tension with colour. It reports, never
writes, and never grants an exception: a page that cannot meet a rule goes to the owner as a decision.

**Score:** 3

#### What makes this deploy extra special

A writer in the Mine folder can now check a chapter before calling it done, instead of the owner
pointing out the same misses after the session reported the folder finished.

**Score:** 3

#### Pull Request

A lifehub obsidian-mine-audit skill owns every rule of the Mine folder

Plugins: dkj-specialists-lifehub

[PR #5334](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5334)

---

### DEPLOY: feat/5330-chapter-parts-are-sections · 20261219-210512Z

In a vault life hub, a large chapter now keeps its parts as `##` sections on one page instead of a hub
page with member pages linked through `Children` (#5330, reversing that half of #5245). Ian merges
existing member pages into their chapter, links point at the section, and a page outside the chapter
layer goes under *See also*; Onyx, the vault schema and the word-count skill follow.

**Score:** 3

#### What makes this deploy extra special

A hub owner gets one page per chapter: no more chapters spread over a hub page and member pages, and
the word-count flag no longer proposes splitting a chapter into child pages.

**Score:** 3

#### Pull Request

A large chapter keeps its parts as sections, no Children pages

Plugins: dkj-specialists-lifehub

[PR #5331](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5331)

---

### DEPLOY: feat/5323-chapter-name-carries-stake · 20261219-201723Z

In a life hub, Ian now names a chapter for what the owner can win or lose with it (*My <stake>*), never
for how pressing it is right now, and a tension that comes only from a deadline becomes a task rather
than a chapter on the Tension board (#5323). Quinn's quest model follows the same rule.

**Score:** 3

#### What makes this deploy extra special

A hub owner sees new chapter names that say why each subject matters, and fewer chapters on the
Tension board that were really just deadlines.

**Score:** 2

#### Pull Request

A chapter's name carries its lasting stake, and deadline-only tension is a task

Plugins: dkj-specialists-lifehub

[PR #5329](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5329)

---

### DEPLOY: feat/5327-hub-question-asked-at-once · 20261219-165111Z

An interactive `obsidian-issues-sweep` now asks the owner every question it parks, as a menu, in the
same turn as its report. It records each answer as the dated decision line, takes the decision label off
and carries out the decided issue in that same run. The question and its label still go into the issue
first, so a *Not now* or an unanswered menu leaves it parked as before. Unattended runs (a Desktop task,
a schedule) keep parking and reporting, and `obsidian-issues-sweep-decisions` now walks only what those
left behind.

**Score:** 3

#### What makes this deploy extra special

The owner no longer has to start a second skill to answer a question asked while they were present.

**Score:** 2

#### Pull Request

lifehub: an interactive obsidian-issues-sweep asks the owner's question at once

Plugins: dkj-specialists-lifehub

[PR #5328](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5328)

---

### DEPLOY: feat/5322-chapter-notes-drop-properties · 20261219-164256Z

A life hub's chapter pages (the owner's own layer) are now written without `Area`, `Kind`, `Form`,
`Summary`, `Why`, `How`, `Parent` or the strong and weak link properties: Ian and Onyx put the links
between chapters as wikilinks under *See also*, only a group page keeps `Children`, and a new log entry
no longer refreshes a chapter's Summary. Other folders keep their own link and Summary properties. A hub
whose schema file held this rule can point it back at the plugin.

**Score:** 3

#### What makes this deploy extra special

A chapter page loses nine properties that repeated what its body and tasks already say.

**Score:** 2

#### Pull Request

lifehub: chapter pages drop Area, Kind, Form, Summary, Why, How, Parent and the Links properties

Plugins: dkj-specialists-lifehub

[PR #5325](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5325)

---

### DEPLOY: fix/5324-check-links-see-also · 20261219-152745Z

A life hub's vault check can now read a chapter page's links from its *See also* section: pass
`-SeeAlsoFolder` with the chapter folder (and `-SeeAlsoHeading 'Zie ook'` in a Dutch hub), and a page
linked there is no longer reported as an orphan, while a dead link under that heading is named. Without
the flag nothing changes.

**Score:** 3

#### What makes this deploy extra special

The orphan check stops flagging every chapter page once chapters lose their link properties.

**Score:** 1

#### Pull Request

vault-check: check-links reads the See-also section of a chapter-layer page

Plugins: dkj-specialists-lifehub

[PR #5326](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5326)

---

### DEPLOY: feat/5318-task-title-imperative-sentence · 20261219-144223Z

A life hub's task cards are now titled as an imperative that reads as a sentence (`Dien de BTW-aangifte
Q4 2026 in`), not as an infinitive followed by a noun phrase (`Indienen BTW-aangifte Q4 2026`). The card's
`**Opdracht:**` line takes the same form, and a recurring copy keeps the whole sentence.

**Score:** 2

#### What makes this deploy extra special

New task titles read as plain language instead of telegram style.

**Score:** 2

#### Pull Request

lifehub: a task title is an imperative that reads as a grammatical sentence

Plugins: dkj-specialists-lifehub

[PR #5321](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5321)

---

### DEPLOY: feat/5317-log-note-folder-property · 20261219-142451Z

A life hub whose store schema declares a folder property now gets it from every writer: a log note, a
moved task and a new or copied task card carry a link to their folder's folder note as their first
property, and no location text where the schema dropped it. A hub without a folder property sees no
change.

**Score:** 2

#### What makes this deploy extra special

A note stops naming its folder twice, once as text and once as a link.

**Score:** 2

#### Pull Request

lifehub: a log note names its folder with a folder link as first property, where the schema declares one

Plugins: dkj-specialists-lifehub

[PR #5320](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5320)

---

### DEPLOY: feat/5314-task-card-optional-props · 20261219-140102Z

A life hub can now drop a task card's processed box, short text, SMART and person properties, where the
card's body already holds the same facts. Without the processed box, a finished card counts as processed
once its closing log note exists; without short text or SMART, the one line and the recurring copy's
assignment come from the body's `**Opdracht:**` line; a person becomes a link in the body. The subject
relation may carry another name than `Dossier`. A hub that keeps these properties sees no change.

**Score:** 2

#### What makes this deploy extra special

A hub's cards stop carrying the same fact twice, in a property and in the body.

**Score:** 2

#### Pull Request

lifehub: a task card's processed box, short text, SMART and person properties optional

Plugins: dkj-specialists-lifehub

[PR #5319](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5319)

---

### DEPLOY: feat/5312-card-links-subject-page · 20261219-112441Z

A life hub can now require every task card to link a subject page: with `subject page required: yes` in
its Tasks settings, a new card's `Dossier` is a subject page (a person or a knowledge page does not
count), written also to a second subject property where the settings name one. An interactive session
asks the owner when no page fits. `inbox-sync` and `inbox-sweep`, which run unattended, never guess:
they leave it empty and name the card in their report. A hub without the setting keeps today's behaviour.

**Score:** 2

#### What makes this deploy extra special

A card that misses its subject page is named in the run's report instead of only showing up later
in the hub's incomplete view.

**Score:** 2

#### Pull Request

lifehub: every task card links at least one subject page (hub setting)

Plugins: dkj-specialists-lifehub

[PR #5316](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5316)

---

### DEPLOY: feat/5310-task-card-no-colour · 20261219-110901Z

A life-hub task card no longer carries a colour: no writer gives a card `Tension`, `Colour` or `Fulfilled`,
because its deadline already sets the tension. `inbox-sync` drops its colour setting, and a goal placed on
a quest's route no longer copies the page's colour. Calendar items keep `Colour` (`agenda-sync` is
unchanged in behaviour), and subject pages keep `Tension` and `Colour`.

**Score:** 2

#### What makes this deploy extra special

A hub's new task cards stop showing up as incomplete for a colour nobody needs to pick.

**Score:** 2

#### Pull Request

lifehub: a task card carries no colour, its deadline sets the tension

Plugins: dkj-specialists-lifehub

[PR #5315](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5315)

---

### DEPLOY: feat/5309-finished-card-stays · 20261219-105454Z

A flat-shape life hub can now keep a finished task card where it is: with the new optional setting
`finished card: stays`, a card is open or closed like a hub issue instead of being moved to the log folder.
`tasks-to-dossier` writes the card's completion date and processed box, and a separate *Task closed* log
linking the card and its dossier. `someday-round` closes a card in place. `task-phases` leaves a closed
card's phase alone and makes no second copy. `inbox-sync` and `inbox-sweep` find a mail's card among
closed cards too. No skill ever sets the done box: only the owner ticks a task off. A hub without the
setting keeps today's move.

**Score:** 3

#### What makes this deploy extra special

A hub that tracks its tasks like issues keeps a closed card where it is, with its own fields and its
log trail intact, so the card's history stays in one place instead of being converted into a log note.

**Score:** 3

#### Pull Request

lifehub: under the flat shape a finished task card can stay in Tasks, open or closed like an issue

Plugins: dkj-specialists-lifehub

[PR #5313](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5313)

---

### DEPLOY: feat/5308-log-trail-heading-setting · 20261219-103634Z

The heading above a note's log trail is now a hub setting: the lifehub writers (Ian and the skills that
write Logbook entries) write the name the hub's Logbook schema file or settings give, `## Log` by default,
instead of a fixed `## Log`. Readers accept that name plus the older `## Log`, `## Logbook` and
`## Bewerkingsgeschiedenis`, and a writer that finds one of those in a note adds its line there rather than
starting a second heading. A hub that names nothing keeps `## Log`.

**Score:** 3

#### What makes this deploy extra special

A hub can rename its trail heading in its own settings without waiting for a plugin release, and a hub
already on `## Logbook` no longer risks a plugin writer adding a second `## Log` heading beside it.

**Score:** 3

#### Pull Request

lifehub: the log-trail heading is a hub setting, ## Log by default

Plugins: dkj-specialists-lifehub

[PR #5311](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5311)

---

### DEPLOY: feat/5302-bwj-asana-sweep · 20261218-153531Z

**The robot can take its work from the Asana board** (#5302). The new scheduled task `bwj-asana-sweep`
runs twice per workday in each BWJ store repo on the robot machine. It triages the cards assigned to the
robot's Asana account into issues, then builds the ready ones. It merges only what no customer sees, and
parks every visible result for the owner.

`check-robot-machine` now also requires the two plugins the sweeps run from and an Asana MCP server set up
on the machine itself, because a claude.ai connector does not load while an API key is set. The
`robot-machine` page names the board as the only intake and says who can give the robot work.
`place-scheduled-tasks` prints a task's own permission line where it has one.

**Score:** 3

#### What makes this deploy extra special

A colleague without a GitHub login can hand work to the robot by assigning a card, and nobody has to
forward it. To use it, place and register the task once per store repo, and set up the Asana server the
check asks for.

**Score:** 3

#### Pull Request

Robot: take work from the Asana board on a schedule (bwj-asana-sweep)

Plugins: dkj-repo-workflow

[PR #5306](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5306)

---

### DEPLOY: feat/5295-repo-sweep-skip-labels · 20261218-151653Z

A repo can now add its own labels to the sweep's skip list: `Get-SweepSkipLabels` in
`scripts/repo-config.ps1` returns label names that `claim-issue` adds to its default parking labels on
`-Candidates` and on a single-issue claim, so a sweep reads such issues as `skipped` instead of `free` and a
single-issue claim warns that they are parked. An explicit
`-SkipLabel` still replaces the whole list, and `-Park` still takes only `awaiting-*` names.

Inside this repo: one more optional record in the script contract and the config blueprint.

**Score:** 2

#### What makes this deploy extra special

A repo that keeps a queue of non-development issues (a robot's instructions, say) declares its label once,
and no sweep takes those issues away from the machine that answers them. A repo that never states the seam
keeps exactly the skip list it had.

**Score:** 3

#### Pull Request

A repo adds its own labels to the sweep's default skip list

Plugins: dkj-repo-workflow

[PR #5307](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5307)

---

### DEPLOY: docs/5303-robot-setup-notes · 20261218-150420Z

**`robot-machine` now says how to set the robot up, not only what it must meet**
([#5303](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5303)). A new "Setting it up" section
carries the steps measured on the robot machine: installing and signing in `gh`, why the scheduled task
must be a local task from the Code tab of the desktop app (a cloud task refuses GraphQL `gh` calls, and
the Cowork side has no Windows `gh`), and allowing only the commands the first run needs. It also states
that the API key pays for the runs, never the app's own sign-in. The `dkj-repo-workflow-bwj` README now
names the account the BWJ robot works under.

**Score:** 2

#### What makes this deploy extra special

N/A: setup notes moved from a private repo into the plugin, with no behaviour change.

**Score:** N/A

#### Pull Request

robot-machine: take over the robot setup notes from the queue repo's README

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5305](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5305)

---

### DEPLOY: feat/5301-retire-robot-send · 20261218-145938Z

**`robot-send` is retired** ([#5301](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5301)).
Colleagues have no GitHub login, so a skill that files GitHub issues for the robot served only the owner.
Work now reaches the robot as a card on the Asana board, a route tracked in
[#5302](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5302). This removal supersedes the
`feat/5296-robot-send-safety-rules` entry in this release.

**Score:** 2

#### What makes this deploy extra special

The skill lived in this repo's `.claude/skills/` and was installed by hand from `main`, not shipped in a
plugin, so a plugin user sees no change. Copies installed by hand as a personal skill
(`~/.claude/skills/robot-send/`) or in claude.ai are removed by hand.

**Score:** N/A

#### Pull Request

Retire robot-send: work reaches the robot through the Asana board

[PR #5304](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5304)

---

### DEPLOY: fix/5299-no-release-repo-clears-pull-external · 20261218-143936Z

`github-issues-sweep` no longer parks a workable issue on a release that will never come. When an
`awaiting-pull-external` issue's upstream pull request has merged in a repo that publishes no releases,
`claim-issue -Candidates` now reads the wait as over (`stale-park`) instead of telling the sweep to move
it to `awaiting-release-external`. Before, such an issue stayed skipped by every sweep after the move.

**Score:** 2

#### What makes this deploy extra special

A consumer whose issues wait on a repo without releases sees those issues come back as workable after the
merge, instead of staying parked until somebody notices.

**Score:** 2

#### Pull Request

claim-issue -Candidates: a merged upstream PR in a repo with no releases clears awaiting-pull-external

Plugins: dkj-repo-workflow

[PR #5300](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5300)

---

### DEPLOY: feat/5296-robot-send-safety-rules · 20261218-142132Z

`robot-send` no longer refuses an instruction that asks the robot to change something. It mirrors the
queue's new rule: the robot follows the `dkj-repo-workflow` constitution's safety rules and may make the
skills' own procedural writes, and the skill stops only on what the robot may never do (a live push, a
release, a message to a person, marking an Asana task complete, merging a visible change unseen, showing
credentials, changing the machine). That is what lets test round 5 send `asana-dave-todo-sweep` and
`asana-dave-inprogress-sweep` to the robot.

**Score:** 3

#### What makes this deploy extra special

The skill lives in this repo's `.claude/skills/` and is installed by hand from `main`, not shipped in a
plugin, so a plugin user does not see it change.

**Score:** N/A

#### Pull Request

robot-send: mirror the robot's new safety-rules limit instead of read-only

[PR #5298](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5298)

---

### DEPLOY: fix/5292-case-variant-uninstall-restore · 20261218-135809Z

**`tidy-machine` reports a checkout recorded under two letter-case spellings, with a repair that no longer
empties its committed settings** ([#5292](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5292)).
New lane 14 names each stale case-variant install record, such as `...\bwj-development\<repo>` beside
`...\BWJ-Development\<repo>`, and hands over its repair:

1. Uninstall from the record's own spelling.
2. Go back, and restore `.claude/settings.json` with `git checkout`, because the uninstall also drops the plugin from that file's
   `enabledPlugins`.

The consumer check's "records disagree" `[ERROR]` now points at that lane. Before, it named no route at
all, and following the documented uninstall left a consumer with `"enabledPlugins": {}`.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Case-variant record removal: print the settings.json restore, name the route, give it a lane

Plugins: dkj-repo-workflow

[PR #5294](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5294)

---

### DEPLOY: fix/5291-update-plugins-case-variant · 20261218-133515Z

**`update-plugins` no longer moves another checkout's plugin record while reporting success for this one**
([#5291](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5291)). Where a checkout's only project
record spells its path in other letter case (`...\bwj-development\<repo>` for `...\BWJ-Development\<repo>`),
the CLI could not find it from the real path and updated a different checkout's record instead, under an
`updated ... for scope project` line. That call is now held. The run then either counts the plugin as
current, or reports it `[STUCK]` with the uninstall-from-the-record's-spelling repair it already printed.
Measured in an `-AllCheckouts` run after the v8.19.0 cut, which moved three of another store checkout's
records.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

update-plugins: skip the project update when only a case-variant record exists

Plugins: dkj-repo-workflow

[PR #5293](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5293)

---

