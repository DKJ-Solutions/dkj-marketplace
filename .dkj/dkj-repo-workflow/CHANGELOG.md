# Changelog

## [Unreleased]

**13 / 15 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5505-ratchet-suite-output · 20261231-153517Z

`check-quality-ratchet.ps1` no longer fails now and then on a busy runner because Windows lost the exit code of a
command that worked. A read whose exit code is lost is asked again, up to three times; if it stays lost, the gate
still fails. `Get-GitFileTextAtRef` does the same for its other callers, `ship-pr` among them. The gate's suite also
prints what the gate said when an exit code is wrong.

**Score:** 2

#### What makes this deploy extra special

A repo that runs the quality ratchet no longer gets an occasional red check on a branch where nothing rose.

**Score:** 2

#### Pull Request

The quality-ratchet gate asks a read again when its exit code was lost

Plugins: dkj-repo-workflow, dkj-specialists-shopify

[PR #5509](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5509)

---

### DEPLOY: docs/5503-relationship-note · 20261231-145019Z

Ian's manual allows one note per relationship beside the group chapter, where a hub has a folder for them.

**Score:** 1

#### What makes this deploy extra special

A life hub can keep the story of one friendship in a note of its own (*My relationship with Anna*) instead of
inside a long chapter about all friends. Ian then knows what goes where: the person in the profile, the story
in the note, the comparison in the chapter. A hub without such a folder changes nothing.

**Score:** 2

#### Pull Request

A life hub may keep one note per relationship beside the group chapter

Plugins: dkj-specialists-lifehub

[PR #5508](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5508)

---

### DEPLOY: fix/5502-decider-body-fallback · 20261231-144613Z

`Get-ParkDecider` no longer claims to read a decider from the issue body, which no caller ever gave it.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

A decider is read from parking comments only, never from the issue body

Plugins: dkj-repo-workflow

[PR #5507](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5507)

---

### DEPLOY: fix/5500-raise-trail-dates · 20261231-142336Z

`audit-mine.ps1 -Raise` reads trail dates inside a callout and in bold, and says when it could read none.

**Score:** 1

#### What makes this deploy extra special

On a life hub whose log trail sits in a callout or has bold dates, raising a page picked the page to drop by
its file name instead of its oldest trail date, and nothing showed it. The dates are now read. Where a page
has trail lines in a date format the script does not know, the plan opens with an `undated:` line naming it.

**Score:** 2

#### Pull Request

Read trail dates in a callout or in bold when raising a page

Plugins: dkj-specialists-lifehub

[PR #5506](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5506)

---

### DEPLOY: fix/5498-park-decider-association · 20261231-132811Z

A `Decider:` line on a parked issue counts only when an owner, member or collaborator of the repo wrote it.

**Score:** 1

#### What makes this deploy extra special

On a public repo, anybody who could comment on a parked issue could name another decider, and the decision and
review sweeps then skipped that issue instead of putting it to the owner. Such a line is now ignored. This
prevents a failure nobody has reported yet; nothing was ever approved or merged by it.

**Score:** 1

#### Pull Request

A Decider line counts only from somebody with a hand on the repo

Plugins: dkj-repo-workflow

[PR #5504](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5504)

---

### DEPLOY: feat/5497-title-max-words · 20261231-131754Z

A life hub can set a maximum number of words for new task and calendar titles.

**Score:** 2

#### What makes this deploy extra special

A life hub can name a `title word limit` (for example `8`) in the settings of `inbox-sync`, `inbox-sweep` and
`agenda-sync`. A new card's title, and a calendar row's own title, then stay within that many words, and the
reason and details go in the first line of the text. A year or period behind a closing comma does not count,
and existing titles are never renamed for their length. A hub that names nothing sees no change, and one that
bridged this in its schema can drop the bridge once it names the limit.

**Score:** 2

#### Pull Request

A new task or calendar title stays within a maximum number of words

Plugins: dkj-specialists-lifehub

[PR #5501](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5501)

---

### DEPLOY: docs/memory-notes-to-docs · 20261230-211636Z

The lessons that only lived in memory notes on one machine are now in the docs. A decision parked on any of this
repo's three owner accounts is put to whoever runs the sweep instead of being skipped, and the brand book README
says which names belong in the Figma `Scale` and `Element` collections.

**Score:** 2

#### What makes this deploy extra special

A repo whose developers hold more than one account can declare them one decider in its own facts, and the decision
and review sweeps then stop skipping issues parked on the other account. Without that declaration nothing changes.

**Score:** 2

#### Pull Request

The last lessons kept in memory notes move into the docs

Plugins: dkj-repo-workflow

[PR #5499](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5499)

---

### DEPLOY: feat/5493-agenda-own-title · 20261230-193648Z

`agenda-sync` can keep the hub's own title on a calendar row, with the Google title literally beside it.

**Score:** 2

#### What makes this deploy extra special

A life hub can name a **Google title property** in **Instellingen agenda-sync**. Its calendar rows then
carry the hub's own title (*Mijn afspraak bij de tandarts*), and the sync compares the property with
Google, so it no longer renames the row back. Optional beside it: a short topic that links to the note the
event is about, one property that shows date and time together, and a birthday reminder row per person
that never goes to Google. The sync never changes or criticises a Google title. A hub that names nothing
sees no change, and one that bridged this in its settings can drop the bridge.

**Score:** 3

#### Pull Request

agenda-sync can keep the hub's own event title beside the Google title

Plugins: dkj-specialists-lifehub

[PR #5496](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5496)

---

### DEPLOY: feat/5492-golive-block-app · 20261230-192701Z

A store can name one GitHub App whose go-live block the closed-message workflow carries, on an issue whose
pull request a person merged.

**Score:** 2

#### What makes this deploy extra special

A store whose build robot works in GitHub Actions can answer `Get-GoliveBlockApp` in
`scripts/repo-config.ps1` with that App's slug. Its go-live block then reaches the requester in Asana, so
nobody has to post it by hand after the merge. It counts only after a person merged the issue's pull
request from a `<prefix>/<n>-...` branch, not through merge-on-green, and every other bot stays untrusted. A store that leaves the function out notices nothing. The
workflow takes the change once its `ref:` line points at this release.

**Score:** 3

#### Pull Request

A store can trust one named GitHub App for the go-live block

Plugins: dkj-repo-workflow-bwj

[PR #5495](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5495)

---

### DEPLOY: fix/5491-shopify-cli-linux · 20261230-191017Z

The bounded Shopify CLI read works under PowerShell 7 on Linux, and its suite now runs on the Linux CI leg.

**Score:** 2

#### What makes this deploy extra special

`push-preview`, and every other script that reads the theme list, no longer stops at that read on a
Linux runner. A store that builds its previews in GitHub Actions on `ubuntu-latest` can call
`push-preview` instead of its own copy of the steps. Nothing changes on Windows.

**Score:** 3

#### Pull Request

push-preview reads the theme list on Linux

Plugins: dkj-repo-workflow-bwj, dkj-specialists-shopify

[PR #5494](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5494)

---

### DEPLOY: feat/5488-wake-wait-vault-app · 20261229-094140Z

All five scheduled life hub routines follow one wait page, which now also counts the 15 minutes from the start of the
vault's own app, where that app is what syncs the vault (#5488).

**Score:** 2

#### What makes this deploy extra special

A scheduled life hub run on a vault that Obsidian Sync keeps up to date no longer starts on a stale vault because Obsidian was
still closed: it starts Obsidian when needed and waits until it has run 15 minutes. A hub whose vault is synced by a
separate service keeps the wait it had. The consuming repo's own facts say which of the two a hub has.

**Score:** 3

#### Pull Request

The lifehub wake wait also counts from the start of the vault's app

Plugins: dkj-specialists-lifehub

[PR #5490](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5490)

---

### DEPLOY: feat/5481-robot-watch · 20261229-092957Z

`robot-watch` in dkj-repo-workflow-bwj: a Windows task on the robot machine reads the Asana board every minute and
starts one capped `claude -p` round for one card. An empty board starts no session. Nothing runs until somebody
installs it with `-Install` (#5481, step 1).

**Score:** 3

#### What makes this deploy extra special

The robot can start on a card within about a minute of the hand-over, without anybody touching the robot machine, and an
idle board costs no tokens. It is off until you install it: disable the 15-minute robot tasks first, add
`ASANA_ROBOT_PAT`, and review the sender list and the allow rules. A real round has not been tested yet, so start with
`-DryRun`.

**Score:** 3

#### Pull Request

A watcher starts the robot's round within a minute of a card being handed over

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5489](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5489)

---

### DEPLOY: fix/5486-owner-second-account · 20261229-085854Z

The repo facts now name `davekokbwj` as Dave's second account, so a decision or a `Not now` recorded from it counts as
the owner's. A `github-issues-sweep-decisions` pass under `DaveKJohn` ignored such a record and asked again (#5486).

**Score:** 2

#### What makes this deploy extra special

This names an owner account of this repo alone; no subscriber sees it.

**Score:** N/A

#### Pull Request

The repo facts name davekokbwj as Dave's second account

[PR #5487](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5487)

---

### DEPLOY: feat/5483-task-card-thing-property · 20261228-231852Z

The life hub team knows a second, optional link on a task card: the one owned thing the task is about, in a property and
folder the hub's Tasks settings name (#5483).

**Score:** 2

#### What makes this deploy extra special

A life hub can name a thing property in its settings, and new and recurring task cards then link the contract, device or app
they are about. It stays empty when there is none, without a report line. Without the setting nothing changes.

**Score:** 3

#### Pull Request

A life hub's task card can link the owned thing it is about in an optional property

Plugins: dkj-specialists-lifehub

[PR #5485](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5485)

---

### DEPLOY: fix/5482-logbook-hook-order · 20261228-225941Z

The life hub's Logbook Stop hook now settles one question at a time: was the session already sent back, does the reply
report a problem at all, and only then whether a Logbook note covers it (#5482).

**Score:** 2

#### What makes this deploy extra special

In a life hub, a session is no longer sent back to write a Logbook note about a step that is still waiting, and an
existing note that covers the problem is enough. A solution now needs a note of its own.

**Score:** 3

#### Pull Request

Logbook Stop hook decides whether a problem is reported before it asks for a note

Plugins: dkj-specialists-lifehub

[PR #5484](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5484)

---

