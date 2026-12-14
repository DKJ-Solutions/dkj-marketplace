# Changelog

## [Unreleased]

**20 / 24 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5090-inbox-sweep-task-added-entry · 20261214-094355Z

`inbox-sweep` now writes a *task added* Logbook entry when it creates a task card, the way
`inbox-sync` already did (#5090): one action Update with the card in `About`, the origin
`inbox-sweep` (not a session's), the Logbook location, and a trail line on the card. Before, the
skill named the origin only for an Update that records a mail's fact, so a sweep could skip the entry
for a new card or log it under a session's origin.

**Score:** 2

#### What makes this deploy extra special

A hub owner can now see in the Logbook which cards the inbox sweep made, the same as for cards from
the inbox sync.

**Score:** 2

#### Pull Request

inbox-sweep writes the task-added Logbook entry for a new card

Plugins: dkj-specialists-lifehub

[PR #5091](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5091)

---

### DEPLOY: docs/5088-placement-writes-action-log · 20261212-210104Z

Ian's manual gains two Logbook rules for a life hub (#5088). **A placement writes its own action log**:
every change a session makes in the hub (placing or extending an analysis, research or a brainstorm,
or changing a skill setting) writes an action Logbook entry in the same turn, with the changed notes
(or a closed hub issue) in `About` and a trail line in each, and later additions to the same work in
the same session extend that one log. **An analysis of a log also lands in its subject**: the result
is placed as its own section in each dossier in the analysed entry's `About`, not only in the entry.

**Score:** 3

#### What makes this deploy extra special

A hub owner no longer has to ask whether a placement was logged, or ask for an analysis to be put in
the dossier of the event it explains: both now happen as part of the placement.

**Score:** 3

#### Pull Request

Ian's manual: a placement writes its own action log, and an analysis of a log lands in its subject

Plugins: dkj-specialists-lifehub

[PR #5089](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5089)

---

### DEPLOY: fix/5085-go-live-sweeps-previews · 20261212-205128Z

`go-live` now ends by sweeping the store's spent preview themes, the step THEME-LIFECYCLE says a
store owes after every live push. Before, no step of release day ran the sweep, so previews piled up
release after release. A store that answers `Get-ShopifyThemeDeleteMarker` has them deleted. A store
that does not answer it gets the delete commands printed for a person to run. A failed sweep stops
with a `-ResumeFrom sweep` line, after the release is already live, cut and announced. The
confirmation go-live asks for now names the sweep (#5085).

**Score:** 3

#### What makes this deploy extra special

A store owner no longer finds dozens of old preview themes eating into Shopify's theme limit. The
release they approved now cleans up after itself.

**Score:** 3

#### Pull Request

go-live sweeps the spent preview themes as its last step

Plugins: dkj-repo-workflow-bwj, dkj-specialists-shopify

[PR #5087](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5087)

---

### DEPLOY: feat/5080-not-planned-withdrawn-message · 20261212-203609Z

`asana-closed-message` now tells the linked Asana task when its GitHub issue is closed as not planned
without an `awaiting-*` label: *"GitHub issue <ref> is **closed as not planned**: no development work will
be done for this Asana task."* Until now that close posted nothing, so the task kept report-issue's "this
Asana task is now in progress" comment for work that was withdrawn (#5080). The card is not moved, and a
card linked only after the close stays silent, because it never got that comment. A duplicate close still
posts nothing.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store, a colleague whose ticket is withdrawn as not planned now reads that on the Asana task,
instead of a card that still says the work is in progress.

**Score:** 3

#### Pull Request

asana-closed-message: tell the task when its issue is closed as not planned

Plugins: dkj-repo-workflow-bwj

[PR #5081](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5081)

---

### DEPLOY: fix/5084-golive-post-needs-link · 20261212-202118Z

`build-golive-block -Post` now refuses a storefront block that is planned for a release and has no
`-Link`. Before, it only warned. The requester then got the live URLs, which show nothing until the
release, and no preview to test on. The refusal names the preview URL as the fix and points at
`branch.<name>.previewTheme`. An already-live block (`-LiveSince`), `-NoStorefrontResult`, the research,
measurement, by-hand and already-fixed forms post as before, and `-Force` is the deliberate valve
(#5084).

**Score:** 3

#### What makes this deploy extra special

A colleague who asked for a storefront change now always gets a page to test before the release,
instead of a message that says where to look and shows nothing yet.

**Score:** 3

#### Pull Request

build-golive-block: -Post refuses a planned storefront block with no -Link

Plugins: dkj-repo-workflow-bwj

[PR #5086](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5086)

---

### DEPLOY: feat/5082-base-property-not-formula · 20261211-155653Z

Ian, the life hub's information architect, now fills a property on the notes when a vault view
(`.base`) needs a value to group, sort or show by. He no longer computes that value with a formula
inside the view. A property can be seen and corrected on the note, moves with it, and `vault-check`
holds it to the schema's value list. A formula stays only for a value that is truly derived, such as a
count or a date difference. The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
(#5082).

**Score:** 2

#### What makes this deploy extra special

A hub owner who asks for a groupable view gets a property they can correct on the note itself,
not a classification hidden inside one view, and needs no hub-local rule to get it.

**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a .base view groups, sorts and shows by a note property, not a formula

Plugins: dkj-specialists-lifehub

[PR #5083](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5083)

---

### DEPLOY: feat/5077-subject-note-timestamps · 20261211-145616Z

A life hub whose schema declares a creation and a last-edit time on its notes now has them kept by
every lifehub writer, not only by Obsidian. The shared vault-writing page
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md))
says a new note gets both at the real clock time and a changed note gets only its last-edit time, and
Ian's manual points to it. An editor plugin never sees a write made on disk, so until now a note a skill
wrote kept stale times (#5077).

**Score:** 2

#### What makes this deploy extra special

A hub that tracks note times sees them stay correct after a skill or Ian writes a note, without a
hub-local rule to say so.

**Score:** 2

#### Pull Request

A vault writer sets a subject note's creation and modification times itself

Plugins: dkj-specialists-lifehub

[PR #5079](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5079)

---

### DEPLOY: fix/5074-closed-message-copy-gate · 20261211-145132Z

The `closed-message-sessioncheck` suite now holds this repo's own `asana-closed-message` workflow copy to
the tree's template, using the session check's own comparison. Before this, the suite read fixtures only,
so #5071 merged a template edit with the copy behind it and only the next session start reported it as
an `[ERROR]`. A PR that changes one of the two files without the other now fails the test gate (#5074).

**Score:** 2

#### What makes this deploy extra special

Nothing reaches a consumer: the assert runs in this repo's own test gate and ships in no plugin.

**Score:** N/A

#### Pull Request

Hold this repo's asana-closed-message workflow copy to its template in the suite

[PR #5078](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5078)

---

### DEPLOY: fix/5067-merge-time-resolves-recheck · 20261211-143957Z

`ship-pr` now repeats the resolves gate's record and resolves-exempt checks against the PR body as it
stands at the merge, not only when `open-pr` ran. An issue that gained an Asana task link (or the record
label) while the ship waited for CI is no longer closed by a `Closes #<n>` already in the body: the merge
is refused and disarmed, and the message says to strip the line and close the issue after the go-live
block (#5067).

**Score:** 2

#### What makes this deploy extra special

The check sits where every merge path passes, so the backstop route of `bwj-label-backstop` and a
consumer store whose card is linked mid-ship are covered by one repair.

**Score:** 1

#### Pull Request

ship-pr re-checks the resolves gate against the PR body right before the merge

Plugins: dkj-repo-workflow

[PR #5072](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5072)

---

### DEPLOY: feat/5068-guard-bwj-subject-label · 20261211-142714Z

A new `dkj-repo-workflow-bwj` guard, `guard-subject-label`, refuses a `gh issue create` on
`DKJ-Solutions/dkj-marketplace` whose title names `dkj-repo-workflow-bwj` while its labels lack `bwj`
(#5068). It points at `report-issue`, which labels the issue and gives it its card on BWJ's Asana board
at filing rather than after the work. Twice on one day (#5046, #5058) such an issue was filed with a
plain create and its card was born late.

Where only the body names the extension, the create passes with a warning: 2 of the 9 issues measured
that way were not BWJ issues. A store session filing with `--repo` is held the same way. A title or
labels the guard cannot read pass with a warning.

**Score:** 2

#### What makes this deploy extra special

Prevents a failure measured twice in one day: an issue about the BWJ extension filed without its card,
so BWJ colleagues saw the card start "in progress" for finished work.

**Score:** 1

#### Pull Request

guard-subject-label: a gh issue create naming the BWJ extension without 'bwj' is refused at filing

Plugins: dkj-repo-workflow-bwj

[PR #5075](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5075)

---

### DEPLOY: fix/closed-message-workflow-drift · 20261211-140802Z

This repo's own `asana-closed-message` workflow matches its template again, so the session start no longer reports it as differing. PR #5071 had added a comment to the template's `types:` block without carrying it into the copy. The missing gate behind that is #5074.

**Score:** 1

#### What makes this deploy extra special

N/A: a comment in this repo's own workflow copy; nothing a consumer takes changes.

**Score:** N/A

#### Pull Request

Bring the asana-closed-message workflow copy back in line with its template

[PR #5076](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5076)

---

### DEPLOY: fix/5070-disarm-before-refusal · 20261211-135614Z

A pull request armed for merge-on-green is now actually disarmed when `ship-pr` refuses it on a
judgement about the branch: the step-list gate, the DEPLOY lock, a required check with no Actions run
behind it, or GitHub refusing the merge. Until now the disarm sat after the refusal's `Write-Error`, which
`ship-pr`'s `'Stop'` makes terminating, so it never ran. The PR stayed armed and could starve the armed
PRs above it. The pin hint on a refused merge now prints too (#5070).

**Score:** 2

#### What makes this deploy extra special

A parser assert keeps a disarm from being written beneath a refusal again.

**Score:** 1

#### Pull Request

ship-pr disarms merge-on-green before a branch-judgement refusal, not after it

Plugins: dkj-repo-workflow

[PR #5073](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5073)

---

### DEPLOY: fix/5066-card-born-after-pr-open · 20261211-134045Z

An Asana card created while the pull request that closes its issue was already open no longer gets
"the result message follows" and the `result-owed` label when that pull request merges (#5066). #5058
skipped only a card created after the close. The `bwj` backstop route makes a card made between PR open
and merge the common case, and #5058's own card was one. `asana-closed-message` now also reads, from the
issue timeline under the `issues` scope it already holds, when the earliest merged same-repo pull
request with a closing keyword against the issue was opened. A card created after that counts as born
after the work. A failed timeline read suppresses nothing.

This changes nothing for a card filed before its work, which is the normal route.

**Score:** 2

#### What makes this deploy extra special

Prevents a failure that has happened once (#5058's card): a BWJ colleague's card announced "in
progress" and then promised a result for work that was already finished, and that promise never comes.

**Score:** 1

#### Pull Request

asana-closed-message: a card created after the closing PR opened owes no result

Plugins: dkj-repo-workflow-bwj

[PR #5071](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5071)

---

### DEPLOY: docs/5065-dossier-page-subtitle · 20261211-132846Z

Ian now writes a one-line `Subtitle` directly above the `Summary` of every dossier page he creates, not
only on folder notes, and keeps it in step when the page's name or subject changes; the `Summary` still
never opens with it. The vault schema reference names the rule, so any writer that creates a page
follows it (#5065).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself; a hub that carried this in its own schema can shrink it back to a reference.

**Score:** 1

#### Pull Request

Ian gives every dossier page a one-line Subtitle, not only folder notes

Plugins: dkj-specialists-lifehub

[PR #5069](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5069)

---

### DEPLOY: docs/5063-single-subfolder-signal · 20261211-130426Z

Ian now treats a folder whose only content is one sub-folder as a signal: he brings it to the owner,
who decides per case to move the content up with `vault-move` or keep the layer; nothing is flattened
automatically (#5063).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself; a hub that carried this in its own rules file can shrink it back to a reference.

**Score:** 1

#### Pull Request

Ian: a folder with a single sub-folder is a signal for the owner, not a ban

Plugins: dkj-specialists-lifehub

[PR #5064](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5064)

---

### DEPLOY: fix/5049-pin-only-test-gate-skip · 20261211-125218Z

The local test gate in `open-pr` and `ship-pr` no longer runs every suite for a branch that only
moves `ref:` pins in CI workflow files, plus its branch document (#5049). `update-plugins
-AllCheckouts` makes exactly that branch when it moves the Asana scripts pin, and it paid the full pool
for it (231 suites in the source repo). The lint gate still runs, and CI still runs every suite before
the merge. Any other changed path or line brings the full gate back.

**Score:** 2

#### What makes this deploy extra special

A maintainer running `update-plugins -AllCheckouts` after a release stops waiting minutes per checkout
on a gate that could not fail, in repos where the gate selects suites.

**Score:** 2

#### Pull Request

A ref-pin-only branch skips the local test gate

Plugins: dkj-repo-workflow

[PR #5062](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5062)

---

### DEPLOY: fix/5058-late-created-card-no-result-owed · 20261211-123747Z

An Asana card created for an issue that had already closed no longer gets "the result message follows"
and no longer labels the issue `result-owed`: `asana-closed-message` compares the task's creation time
with the issue's close and posts nothing for a card born after the work. A colleague's task linked after
the close still gets the close's message (#5058).

**Score:** 2

#### What makes this deploy extra special

It stops a false `[ERROR]` from `closed-message-sessioncheck` that otherwise repeats at every session
start until someone writes a result message nobody was waiting for.

**Score:** 2

#### Pull Request

A card created after the issue closed gets no 'result follows' and no result-owed label

Plugins: dkj-repo-workflow-bwj

[PR #5060](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5060)

---

### DEPLOY: docs/5057-subject-page-lemma-name · 20261211-122405Z

In a hub that declares the flat shape, Ian now names a subject page as a lemma (the subject itself, no
sentence or verb), merges a story into the page when that lemma already exists, and splits a subject
past the split threshold into a main page with sub-pages; Quinn's quest is a note of its own on the plans
side, carrying the title-style name, the why, the how and its route in its own `Tasks` (#5057).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

A page in Subjects is named as a lemma; a title-style name belongs in Plans

Plugins: dkj-specialists-lifehub

[PR #5059](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5059)

---

### DEPLOY: fix/5051-closeout-gate-suite-project-dir · 20261211-121015Z

`closeout-gate.tests.ps1` no longer fails when `CLAUDE_PROJECT_DIR` is set, so `update-plugins
-AllCheckouts` can ship its scripts pin in this repo again (#5051).

**Score:** 2

#### What makes this deploy extra special

A test-only change in the source repo; nothing a consumer takes changes.

**Score:** N/A

#### Pull Request

closeout-gate suite isolates CLAUDE_PROJECT_DIR

[PR #5055](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5055)

---

### DEPLOY: docs/5052-logbook-about-issue-id · 20261211-115751Z

A Logbook note that links a hub issue in `About` now shows the issue's id as the link text, in Ian's
manual and in the skills that write those notes; a story, fact or person there keeps its name (#5052).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

An issue in a Logbook note's About shows its id as link text

Plugins: dkj-specialists-lifehub

[PR #5056](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5056)

---

### DEPLOY: docs/5047-flat-subject-page-no-status · 20261211-114344Z

In a hub that declares the flat shape, Ian no longer writes a lifecycle `Status` on a subject page,
and Quinn's flat quest ends with the owner choosing the outcome: progress is read from the page's task
cards and its outcome (#5047).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

A subject page in a flat vault carries no Status; progress comes from its tasks

Plugins: dkj-specialists-lifehub

[PR #5054](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5054)

---

### DEPLOY: fix/asana-scripts-pin-8-13-0 · 20261211-113231Z

The Asana workflows check the shared scripts out at v8.13.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.13.0

[PR #5053](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5053)

---

### DEPLOY: docs/5046-requested-asana-comment-header · 20261211-111617Z

An Asana comment a session composes because the owner asked for it no longer carries the scripted
`— Claude Code automation 🤖` header: its first line names who posted it and for whom, in the
colleague's language (#5046). Scripted comments keep the header.

**Score:** 2

#### What makes this deploy extra special

Colleagues stop reading a hand-composed update as a scripted message.

**Score:** 2

#### Pull Request

A requested Asana comment gets its own disclosure line, not the automation header

Plugins: dkj-repo-workflow-bwj

[PR #5050](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5050)

---

### DEPLOY: fix/5041-prune-merged-spent-batches · 20261211-103825Z

`prune-merged -IncludeRemote` now hands over the delete line for a spent `merge-batch/*` branch on
the remote instead of keeping it as live work (#5041).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: the CI batch sweep already deletes spent batches, so this only stops a manual
remote triage from misreading the ones it has not reached yet.

**Score:** 1

#### Pull Request

prune-merged recognises spent merge-batch branches

Plugins: dkj-repo-workflow

[PR #5048](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5048)

---

