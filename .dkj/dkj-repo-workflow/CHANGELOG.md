# Changelog

## [Unreleased]

**8 / 13 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5279-birthday-profile-property · 20261218-122733Z

In a life hub whose `agenda-sync` settings name a birthday property on the People store, a birthday
lives on the person's profile as month and day instead of as an Agenda row. `agenda-sync` fills an empty
property, reports a differing one and skips a person without a profile. `agenda` reads the property
next to the rows for its 8-week walk and gift steps, and writes a new birthday to the profile. The type
test now asks what in an event is the owner's before asking whether it happens anyway. Hubs without the
setting are unchanged.

**Score:** 2

#### What makes this deploy extra special

A birthday is kept once, on the person, rather than as a calendar row beside their profile.

**Score:** 2

#### Pull Request

agenda-sync, agenda: birthdays as a profile property

Plugins: dkj-specialists-lifehub

[PR #5290](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5290)

---

### DEPLOY: fix/robot-send-cloud · 20261218-121233Z

`/robot-send` now works in a cloud session as well as on a desktop. It files and reads the queue through
the REST API, since a cloud session closes GraphQL, accepts the GitHub account a cloud session acts as,
and attaches the queue repo itself when the session cannot reach it yet. It names the queue repo by its
new name, `dkj-robot-bwj`, since a cloud session does not follow the redirect from the old one.

**Score:** 3

#### What makes this deploy extra special

N/A: the skill is local to this repo and ships in no plugin.

**Score:** N/A

#### Pull Request

robot-send works in a cloud session

[PR #5288](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5288)

---

### DEPLOY: fix/5286-lane11-record-spelling · 20261218-115201Z

`tidy-machine`'s lane 11 now hands over a retired-name uninstall with a `cd` to the record's own spelling
and the `CLAUDE_PROJECT_DIR` line to set alongside it, whenever that spelling differs from the checkout's,
a case-only difference included (#5286). The CLI matches the record case-sensitively, so the line it
printed before failed with "not installed in project scope" for a checkout spelled `bwj-development`
on disk but `BWJ-Development` in the record.

**Score:** 2

#### What makes this deploy extra special

The uninstall `tidy-machine` hands over for a retired plugin name now works the first time, even when
the folder's capitals differ from how the record spells it.

**Score:** 2

#### Pull Request

tidy-machine lane 11 hands over the run-from lines in the record's own spelling

Plugins: dkj-repo-workflow

[PR #5289](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5289)

---

### DEPLOY: docs/5274-no-decision-question-for-fact-folders · 20261218-113851Z

In a hub with the flat, question-driven shape, a folder whose subfolder a fixed fact settles (the year
of an event, the tempo in a playlist's name) no longer gets a decision question or the shared-test
embed. Its folder note lists one `##` heading per subfolder, each with a one-line description, and
`inbox-sync` places a card there by that fact instead of reporting a crack.

**Score:** 2

#### What makes this deploy extra special

Year folders stop asking "which year?", and there is no new answer to add each January.

**Score:** 2

#### Pull Request

Ian's manual: a decision question only where the boundary can be vague

Plugins: dkj-specialists-lifehub

[PR #5285](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5285)

---

### DEPLOY: fix/5280-refuse-second-asana-task · 20261218-113254Z

`guard-asana-mirror` now refuses an Asana create-task call for a GitHub issue whose body already links a
task (an `asana-task` marker), and `report-issue` step 2 says to use that task instead (#5280). One issue
was mirrored twice on December 18, 2026, and then neither its go-live block nor its merge would run
until a card was removed by hand.

**Score:** 2

#### What makes this deploy extra special

A store session can no longer give one issue two Asana cards, which left the issue unshippable.

**Score:** 2

#### Pull Request

guard-asana-mirror refuses a second Asana task for an issue that already links one

Plugins: dkj-repo-workflow-bwj

[PR #5282](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5282)

---

### DEPLOY: docs/robot-send-personal-skill · 20261218-111248Z

`/robot-send` no longer calls itself repo-local: it says it also runs on another machine as a personal
skill, installed with the one line in the queue repo's README.

**Score:** 1

#### What makes this deploy extra special

The skill is not shipped in a plugin and reaches no subscriber.

**Score:** N/A

#### Pull Request

robot-send says it also runs as a personal skill

[PR #5284](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5284)

---

### DEPLOY: feat/robot-send-sender-line · 20261218-105627Z

`/robot-send` now ends every instruction it files with a `Sent by:` line naming the Claude account
signed in on the sending machine, read from `claude auth status`. It is a label for whoever reads the
queue, not proof: the robot still decides by who filed the issue.

**Score:** 2

#### What makes this deploy extra special

The skill is repo-local to this checkout and reaches no subscriber.

**Score:** N/A

#### Pull Request

robot-send names the sending Claude account in the issue

[PR #5283](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5283)

---

### DEPLOY: fix/5275-parked-filing-created-comment · 20261218-103739Z

A colleague's Asana ticket filed already parked on its requester (the stage map's `NeedsInfoLabel`) now
keeps its card in `NeedsInfo`, and its `created:` comment says *"this Asana task waits on more
information"* instead of *"now in progress"* (#5275). `report-issue`, `asana-intake`, the workflow page
and `asana-closed-message`'s net all name the same form, so the card no longer claims work it is waiting
to start.

**Score:** 2

#### What makes this deploy extra special

A requester whose ticket waits on their own answer is no longer told it is in progress.

**Score:** 2

#### Pull Request

report-issue: a ticket filed parked on its requester keeps NeedsInfo, with a waiting created: comment

Plugins: dkj-repo-workflow-bwj

[PR #5281](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5281)

---

### DEPLOY: fix/robot-send-dkj-robot · 20261218-100222Z

The robot's queue repo was renamed from `robot-queue` to `dkj-robot`, so `/robot-send` now files and
reads its issues there by the new name instead of leaning on GitHub's rename redirect.

**Score:** 2

#### What makes this deploy extra special

The skill is repo-local to this checkout and reaches no subscriber.

**Score:** N/A

#### Pull Request

robot-send names the queue repo by its new name, dkj-robot

[PR #5278](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5278)

---

### DEPLOY: fix/5269-pin-judged-on-fetched-trunk · 20261218-094041Z

`update-plugins` step 2b now fast-forwards a store's trunk to origin before it judges the Asana
workflows' scripts pin. Before, a trunk behind origin reported a pin move that origin had already
merged, then failed with "the branch already exists, but it has no PR at all" and exited 1. If origin
cannot be fetched, or the trunk is dirty or has diverged, the step now says so and writes nothing.

**Score:** 2

#### What makes this deploy extra special

An `-AllCheckouts` run no longer fails on a store whose pin already moved on origin.

**Score:** 2

#### Pull Request

update-plugins step 2b judges the scripts pin on a fetched, fast-forwarded trunk

Plugins: dkj-repo-workflow

[PR #5276](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5276)

---

### DEPLOY: feat/5272-robot-send · 20261218-091252Z

A repo-local `robot-send` skill sends an instruction to Claude on the robot machine through the private
queue repo `DKJ-Solutions/dkj-robot`, and reads the answer back (#5272). It is a first test round: the
robot reads and reports only, and takes only the owner's own issues.

**Score:** 2

#### What makes this deploy extra special

N/A: the skill is local to this repo and ships in no plugin.

**Score:** N/A

#### Pull Request

robot-send skill: send an instruction to the robot machine

[PR #5273](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5273)

---

### DEPLOY: fix/5270-pin-branch-merged-return-route · 20261218-085822Z

When `update-plugins` finds a bwj store checkout still on a `fix/asana-scripts-pin-*` branch whose PR has
already merged, step 2b now says so and gives the way back (`git checkout <trunk>`, then `prune-merged`).
Before, it advised shipping the branch through a PR, and following that pushed the merged-and-deleted
branch back to origin.

**Score:** 2

#### What makes this deploy extra special

A store maintainer whose update run left a checkout on a merged pin branch is no longer led into
re-pushing that branch.

**Score:** 2

#### Pull Request

update-plugins step 2b: a pin branch whose PR merged gets the return route, not ship-pr

Plugins: dkj-repo-workflow

[PR #5271](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5271)

---

### DEPLOY: fix/5267-stuck-case-record-repair · 20261218-083124Z

`update-plugins` reports `[STUCK]` when this checkout's record did not move. If the record's path differs
from the checkout's only in letter case, the repair it prints now works. It switches to the record's own
spelling for the uninstall, restores `.claude/settings.json` (the uninstall empties its
`enabledPlugins`), and then reinstalls from the checkout. Before, it printed an uninstall that the CLI
refused and an install that left two conflicting records.

**Score:** 2

#### What makes this deploy extra special

The `[STUCK]` repair now leaves one current record, not two conflicting ones.

**Score:** 2

#### Pull Request

update-plugins [STUCK] repair for a case-differing record path

Plugins: dkj-repo-workflow

[PR #5268](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5268)

---

