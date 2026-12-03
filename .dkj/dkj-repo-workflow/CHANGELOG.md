# Changelog

## [Unreleased]

**15 / 19 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4773-vault-check-script · 20261203-181313Z

A lifehub vault gets its orphan and dead-link check: the new `vault-check` skill reads the vault's
frontmatter and lists every wikilink whose target file does not exist and every node with no live
strong link, writing nothing. Onyx names the check as owed in his deliverable and the main thread runs
it, since he has no shell.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a markdown vault now learns which notes hang loose in the brain and which links point
nowhere, a check that until now silently never ran there.

**Score:** 3

#### Pull Request

A lifehub vault-check script lists dead wikilinks and orphan nodes

Plugins: dkj-specialists-lifehub

[PR #4775](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4775)

---

### DEPLOY: fix/4809-inbox-sweep-decision-label · 20261203-164622Z

The lifehub `inbox-sweep` skill named the GitHub decision label by its retired name, `awaiting-decision`, as the model for the Gmail decision label. It now names `awaiting-decision-dev`, which matches `obsidian-issues-sweep`. A hub that already has a Gmail label keeps it, because the name is read from the hub's settings. This prevents a new hub from creating its Gmail decision label under the retired name.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

inbox-sweep names the GitHub decision label by its retired name awaiting-decision

Plugins: dkj-specialists-lifehub

[PR #4811](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4811)

---

### DEPLOY: fix/4800-merge-match-head · 20261203-164132Z

`ship-pr` now pins its merge to the head the certifying CI run tested (`gh pr merge --match-head-commit`). A push to the branch after step 3b's staleness reading makes GitHub refuse the merge instead of merging a head that reading never covered; the refusal says so, and a re-run certifies the new head. Certifying runs that do not name one head (they disagree, or a `head_sha` does not read) refuse the merge rather than ship it unpinned. Where step 3b read no run (`-SkipStaleCheck`, no required check) the merge stays unpinned, as before, and the run says so. This prevents a failure that has not happened yet: an uncertified head merged in the seconds, or the forward lap, between the certificate and the merge.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

ship-pr pins the merge to the certified head

Plugins: dkj-repo-workflow

[PR #4804](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4804)

---

### DEPLOY: feat/4808-hub-sweep-awaiting-labels · 20261203-162831Z

`obsidian-issues-sweep` now parks a hub issue labelled *waiting on a release*
(`awaiting-release-external` by default) until the inbound it cites as `owner/repo#n` is closed as
completed and named in the installed plugin, then lifts the label and works it in the same sweep. An
owner's question now also carries *waiting on the owner's choice* (`awaiting-decision-dev`), which
`obsidian-issues-sweep-decisions` takes off with the decision line. Both names come from the hub's
settings; a hub without a labels property is unchanged
([#4808](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4808)).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner no longer re-checks release-waiting issues by hand each sweep, and sees at a glance
which issues wait on their answer, once their hub's settings name a labels property.

**Score:** 3

#### Pull Request

The hub issues sweep parks an issue waiting on a release, and labels an owner's question

Plugins: dkj-specialists-lifehub

[PR #4810](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4810)

---

### DEPLOY: feat/4803-conditional-store-grouping · 20261203-161439Z

A life-hub store can now pick its folder per card by the card's state, through a grouping table in the
hub's settings: a condition (a checkbox set, a select value) mapped to a grouping, first match wins,
with a default for the rest. `tasks-to-dossier` moves a card into its new folder the moment it logs it,
through `vault-move`, so a processed task can go to a year folder while open ones stay grouped by area.
`task-phases` and `inbox-sync` write new and copied cards under the same table.

**Score:** 3

#### What makes this deploy extra special

A hub owner whose done tasks pile up between the open ones can have them filed away per year
automatically, without the open cards moving every day.

**Score:** 3

#### Pull Request

A store's grouping can depend on a row's state

Plugins: dkj-specialists-lifehub

[PR #4807](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4807)

---

### DEPLOY: feat/4789-batch-lap-merge-on-green · 20261203-160156Z

The merge-on-green sweep gains a batch lap. When two or more armed pull requests are eligible at once, it
merges them all onto `main` as one `merge-batch/<run>` branch, which CI certifies in one run. `ship-pr`'s
step 3b accepts that run for each member whose merge produces the batch's prefix tree (the changelog and
branch documents aside), and waits for it while it is still running, instead of a forward lap per pull
request. The merge-commit certificate (#2303) skips the suites when the merged tree is a green batch's
tree, and a batched merge wakes the next sweep at once. A red batch certifies nothing, and every member
laps one at a time as before.

**Score:** 3

#### What makes this deploy extra special

A burst of pull requests that go green together no longer merges one CI cycle apart: on December 3, 2026
ten took two and a half hours, where a batch takes one CI run plus a short sweep per member. For now this
reaches the source repo's own sweep only; a consumer's merge-on-green template is unchanged.

**Score:** 3

#### Pull Request

merge-on-green: a batch lap certifies armed PRs that go green together in one CI cycle

Plugins: dkj-repo-workflow

[PR #4805](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4805)

---

### DEPLOY: feat/4802-dossier-archive-folder · 20261203-154950Z

Ian's manual now says where a finished dossier goes in a vault grouped per life area: into
`<area>/<archive folder>/` inside its own area, through `vault-move` with every link rewritten, and
back out when its status turns active again. The archive folder ends the grouping and never counts as
full. Folder name and finished values come from the hub's own settings; none named means the rule is
off ([#4802](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4802)).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner whose area folders fill up with closed dossiers gets them moved out of sight once
their hub names an archive folder; nothing changes for a hub that names none.

**Score:** 3

#### Pull Request

A finished dossier moves to an archive folder inside its life area

Plugins: dkj-specialists-lifehub

[PR #4806](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4806)

---

### DEPLOY: fix/4790-refresh-suite-durations · 20261203-154019Z

The per-suite CI duration hints that pack the test shards are re-recorded from current CI runs. The
old file predated the split of the two heaviest suites (#4437), so it lacked 17 suites and charged each of
them a 465 s maximum that no suite reaches any more.

**Score:** 2

#### What makes this deploy extra special

Nothing reaches a consumer: the durations file packs this repo's own CI shards.

**Score:** N/A

#### Pull Request

suite-durations.json predates the #4437 split: refresh it from current CI runs

[PR #4794](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4794)

---

### DEPLOY: feat/4793-game-designer-quinn · 20261203-152825Z

The life-hub team gains a seventh specialist, Quinn 🗺️ (04-35), a game designer who turns a large,
deadline-free personal project into an MMORPG-style questline: chapters and quests with one completion
condition each, XP, levels, unlocks and real-life loot, pacing with early wins, and the fields and views
that show it in the hub. Rewards follow real progress only, and nothing punishes the player for a pause:
no streak resets, no lost XP.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner stuck in front of a big project can ask Quinn to design it as a questline that shows the
whole route and makes the next step feel worth doing.

**Score:** 3

#### Pull Request

A new life-hub specialist: Quinn, a game designer for questlines and reward loops

Plugins: dkj-specialists-lifehub

[PR #4801](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4801)

---

### DEPLOY: fix/4791-handoff-skips-settle-window · 20261203-151621Z

A pull request shipped with `ship-pr -HandOff` now carries a second label, `merge-on-green-handoff`, and
the merge-on-green sweep merges it as soon as its required checks are green, instead of waiting out the
10-minute settle window first. That window exists to avoid racing a live `ship-pr`, and a hand-off has none
(#4791 measured 12.9-14.8 min from green to merge on every swept PR). Every other refusal still holds, and a
live `ship-pr` that arms the PR again lifts the label, so the window comes back when a session is watching.

**Score:** 3

#### What makes this deploy extra special

A maintainer who runs an issue sweep sees each handed-off pull request land about ten minutes sooner.

**Score:** 2

#### Pull Request

A handed-off PR skips the merge-on-green settle window

Plugins: dkj-repo-workflow

[PR #4795](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4795)

---

### DEPLOY: feat/4797-lifehub-placement-block · 20261203-145934Z

The rule that a life-hub worker never lands anything in the brain itself, opens no PRs and delivers a complete final message for Ian to place was copied near-verbatim into four life-hub agent defs. It now has one source, `lifehub-placement-boundary`, filled into those four defs only; each role's own tail (the PR hand-off, the references store) stays a local bullet. This prevents the four copies from drifting apart.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Promote the life-hub placement boundary to a shared block

Plugins: dkj-specialists-lifehub

[PR #4798](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4798)

---

### DEPLOY: feat/4792-measure-prs · 20261203-145045Z

A new skill, `measure-prs`, times each recently merged pull request from GitHub data and splits its
open-to-merge time into CI, forward laps, waiting in line and green-to-merge, with a total per phase. It
needs only `gh`, writes nothing, and works in a private repo as well.

**Score:** 3

#### What makes this deploy extra special

A maintainer who finds merging slow can now see where the minutes go, per pull request, instead of
guessing. On this repo it showed that two thirds of a PR's time was waiting, not testing.

**Score:** 2

#### Pull Request

A stopwatch for pull requests: measure-prs times each merged PR from GitHub data

Plugins: dkj-repo-workflow

[PR #4796](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4796)

---

### DEPLOY: docs/4782-update-name-starts-with-date · 20261203-143720Z

In a vault, an Update's file name now begins with the date from its own date property
(`YYYY-MM-DD <what happened>`): Ian's manual states it for every writer of the updates store, with an
old name renamed through `vault-move` so its links follow, and `inbox-sweep` names a new Update that way.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner's updates folder sorts by date in the file explorer, with no stray names at the end.

**Score:** 2

#### Pull Request

An Update's file name begins with its date: YYYY-MM-DD what happened

Plugins: dkj-specialists-lifehub

[PR #4788](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4788)

---

### DEPLOY: docs/4780-task-card-is-owners-work · 20261203-142118Z

Ian's manual, `inbox-sync` and `inbox-sweep` now hold that a task card is work the owner does
personally (a choice, a login, something on a device a session cannot reach), and that work on a
repository or plugin is an issue in its tracker instead; an existing card of that kind is closed with
the issue number in its note.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner's task list no longer fills with cards about the tooling between their own tasks: that
work goes to the tracker where a session can pick it up.

**Score:** 2

#### Pull Request

Ian: a task card is the owner's own work; repo or plugin work is an issue

Plugins: dkj-specialists-lifehub

[PR #4787](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4787)

---

### DEPLOY: feat/4781-someday-round · 20261203-140517Z

The lifehub gains a `someday-round` skill: once a quarter it puts every someday task card older than the
settings' threshold to the owner, one at a time, to keep, plan with a deadline the owner gives, or move
into its dossier as a line under a *Someday* heading and archive. Nothing is written without the owner's
answer, and a moved card is archived rather than ticked done.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner whose task board drowns in old someday wishes gets a round that clears them out, one
decision per card, without losing any.

**Score:** 3

#### Pull Request

A quarterly someday-round skill puts old someday cards to the owner: keep, plan, or to the dossier

Plugins: dkj-specialists-lifehub

[PR #4786](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4786)

---

### DEPLOY: docs/4779-ring-gives-person-dossier · 20261203-134919Z

Ian's manual now says when a person dossier is created: everyone the owner places in a ring of
closeness gets one, a dossier holding only its ring and relation is complete, and a birthday or other
calendar entry alone creates none but links to the dossier where it exists.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner's person dossiers follow the rings rather than chance, and a calendar full of
birthdays no longer seeds dossiers nobody placed.

**Score:** 2

#### Pull Request

Ian: everyone in a ring of closeness gets a person dossier; ring and relation alone are valid content

Plugins: dkj-specialists-lifehub

[PR #4784](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4784)

---

### DEPLOY: docs/4778-empty-idea-dossier · 20261203-133337Z

Ian's manual now holds that a dossier exists only once something is in it: an idea for a topic is a
line in its parent's text or a task card, and an existing empty *Idea* dossier (no children, next to no
text) has its name moved to its parent's text and is archived, not deleted. A person dossier and a
dossier embedding a table or view are not empty.

**Score:** 2

#### What makes this deploy extra special

A lifehub owner no longer finds Ian creating skeleton dossiers ahead of time, which look like topics in
the file explorer while holding nothing, and Ian tidies the ones already there.

**Score:** 2

#### Pull Request

Ian: a dossier exists only once something is in it

Plugins: dkj-specialists-lifehub

[PR #4783](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4783)

---

### DEPLOY: feat/4777-unused-scripts-sessioncheck · 20261203-132612Z

A new session check, `unused-scripts-sessioncheck`, lists the scripts under `scripts/` that no hook,
CI workflow, skill or other script names and that neither Claude's transcripts of the checkout nor the
machine's shell history show being run. It only reports; a script kept on purpose goes in
`Get-UnusedScriptAllowlist` in `scripts/repo-config.ps1` with its reason.

**Score:** 3

#### What makes this deploy extra special

A maintainer of a repo running the workflow sees at session start which helper scripts have gone
unused, so they can delete them instead of reading, reviewing and keeping them in step with the rest.

**Score:** 2

#### Pull Request

Session check: repo scripts nothing has used

Plugins: dkj-repo-workflow

[PR #4785](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4785)

---

### DEPLOY: feat/4763-vault-move-script · 20261203-130652Z

The lifehub gains a `vault-move` skill: one script that moves a vault note or a dossier subtree and
rewrites every wikilink that carried the old path, with a dry run and refusals for anything that would
overwrite or leave the vault. Ian, who has no shell, now names each owed move and word count in his
deliverable for the main thread to run, instead of leaving a copy behind or counting by hand.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner on a vault no longer ends up with a duplicate note after Ian moves or archives a
dossier, and its links follow the move.

**Score:** 3

#### Pull Request

A vault-move script moves a note or subtree and rewrites its wikilinks, for agents without a shell

Plugins: dkj-specialists-lifehub

[PR #4772](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4772)

---

