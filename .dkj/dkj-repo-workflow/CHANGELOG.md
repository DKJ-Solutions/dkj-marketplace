# Changelog

## [Unreleased]

**38 / 44 minor entries** <!-- pending-tally -->

### DEPLOY: fix/5473-robot-comment-wording · 20261228-213832Z

The Asana robot's comments now read `Robot has started` and `Robot has stopped unexpectedly` with a one-line
reason, the state word in bold and no machine name (#5473). A shipped run posts none of its own: the closed
message is its ending, and the skip rule in both robot prompts counts it as the result. `-Robot finished`,
`-Status`, `-Link` and `-Machine` of `asana-comment-text.ps1` are retired. A robot machine refreshes its placed
task prompts with `scheduled-tasks` after the plugin update.

**Score:** 2

#### What makes this deploy extra special

A colleague reads on their own card that the robot has started, or that it stopped and why, in the same form as
every other automated comment. Whoever runs a robot machine refreshes the placed prompts once after updating.

**Score:** 3

#### Pull Request

the robot's Asana comments read 'Robot has started' and 'Robot has stopped unexpectedly' with a short reason

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5480](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5480)

---

### DEPLOY: feat/5477-ai-radar-verdict-apart · 20261228-213442Z

`ai-radar` can now keep the verdict on the owner's setup apart from the news item. Where the settings
declare it, a new item is a note in a general news folder that never changes after its run, and the same
run adds one verdict line to a property of a list note, in the format of that list's schema file. The
judging pass rewrites that line and never the note. The rules are on `ai-radar/verdict-apart.md`, read
only by a hub that declares it; every other hub works as before.

**Score:** 3

#### What makes this deploy extra special

A vault that shares one news folder across subjects and vendors no longer needs its own settings text to
work around the skill, and everything about the owner's own setup stands in one list.

**Score:** 3

#### Pull Request

ai-radar: keep the verdict apart from the news item

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5479](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5479)

---

### DEPLOY: feat/5465-year-split-endpoint · 20261228-212043Z

A folder split only into year folders is now an endpoint in Ian's manual, so it collapses in the file explorer together
with its year folders. `vault-check` agrees: it asks one view and one snippet line for the folder itself and nothing for
the year folders below it, and a snippet line that does name a year folder is not called stale (#5465).

**Score:** 2

#### What makes this deploy extra special

A vault with a log, transactions or a changelog per year gets one rule for all of them, and a new year needs no new
snippet line or view.

**Score:** 2

#### Pull Request

Ian: a folder split only into year folders collapses like an endpoint

Plugins: dkj-specialists-lifehub

[PR #5478](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5478)

---

### DEPLOY: feat/asana-github-ref-parenthesized-link · 20261228-210419Z

Every Asana message the BWJ workflow posts (created, waiting, closed, reopened, on hold, withdrawn, live) now
shows the GitHub reference in parentheses, `GitHub issue (owner/repo#n) is ...`, so the reference reads apart
from the sentence around it. It stays plain text, not a link (#5379), and a created comment in the earlier
form is still recognised, so no task gets a second one.

**Score:** 2

#### What makes this deploy extra special

A colleague reading an Asana task sees the issue reference set apart in parentheses; nothing else changes for them.

**Score:** 1

#### Pull Request

Asana automation messages show the GitHub reference in parentheses

Plugins: dkj-repo-workflow-bwj

[PR #5474](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5474)

---

### DEPLOY: fix/5472-golive-block-no-cadence · 20261228-171004Z

The go-live block no longer promises a release day in a repo that has none. In a repo that declares
`Get-ShopifyRepoHasNoStore`, such as this one, it says the change goes along with the next release and that no
day is planned. Before, it named the BWJ stores' next Monday, so a requester was told a date nobody had set
(#5451). Passing `-ReleaseDay` or `-From` still names a day. A store repo sees no change.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

build-golive-block: a repo without a store is promised no release day

Plugins: dkj-repo-workflow-bwj

[PR #5476](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5476)

---

### DEPLOY: fix/5471-handover-link-verified · 20261228-170614Z

`build-handover-page.ps1` now prints the handover link only where the port in the Admin state file answers `/whoami`
with this checkout's root hash. Otherwise it prints the line that starts this checkout's Admin, and Admin answers an
unknown handover name with a 404 instead of a 200 (#5471).

**Score:** 2

#### What makes this deploy extra special

A store owner who receives a preview handover no longer gets a link that opens another store's empty Admin page.
Since Admin went off by default, the session now gets the line that starts Admin, and the second run's link works.

**Score:** 3

#### Pull Request

build-handover-page: a handover link only where this checkout's Admin serves it

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5475](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5475)

---

### DEPLOY: feat/5466-own-icon-per-folder · 20261228-163219Z

Every folder in a vault that has an icon now has its own. No two folders share an icon, wherever they
sit, and a generic folder icon is never chosen. Ian checks the Iconize settings file for the icon before
setting it.

**Score:** 2

#### What makes this deploy extra special

Your vault's icons tell folders apart again. Before, a session could give two folders the same generic
icon. Your vault's own rules file can drop its copy of this rule and point to the manual instead.

**Score:** 2

#### Pull Request

Ian: every folder in the vault has its own icon, never one shared or generic

Plugins: dkj-specialists-lifehub

[PR #5470](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5470)

---

### DEPLOY: feat/5463-revert-sibling-collapse · 20261228-161828Z

Reverts the sibling rule for expanding (#5430), which has not shipped in a release yet. Sibling folders
in a vault may mix expanded and collapsed folders again: an endpoint folder collapses and a folder with
subfolders expands, whatever its siblings do. `vault-check` no longer reports `endpoint-snippet-mixed`.
The icon rule stays: sibling folders all have an icon or none do.

**Score:** 2

#### What makes this deploy extra special

The entry for PR #5432 no longer applies: your vault's snippet lists each endpoint on its own, as before
that change.

**Score:** 2

#### Pull Request

Ian: revert #5430, sibling folders may mix expanded and collapsed

Plugins: dkj-specialists-lifehub

[PR #5469](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5469)

---

### DEPLOY: fix/5460-asana-comment-text-utf8-bytes · 20261228-161350Z

`asana-comment-text.ps1` now hands over the automation header intact on every console. On a console with
another code page than UTF-8 the header came out as `- Claude Code automation ??`, and a session that posted
it as the page says put a broken line on an Asana card that nobody can edit afterwards. The script now writes
UTF-8 bytes itself when it runs as its own process.

**Score:** 2

#### What makes this deploy extra special

The line that tells a colleague that a comment is automated always shows its dash and robot on the Asana
card. Before, on some computers it could show as question marks, for good.

**Score:** 2

#### Pull Request

asana-comment-text: the automation header survives a non-UTF-8 console

Plugins: dkj-repo-workflow-bwj

[PR #5468](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5468)

---

### DEPLOY: feat/5458-ai-radar-folder-topic · 20261228-160912Z

`ai-radar` now supports a topic kept as a folder with one note per item, besides a topic page with
items as sections. The settings declare it per topic. A new item becomes a new note in that folder, in its
grouping subfolder, with its name, properties and body taken from the folder's schema file. An addition
edits that note, and the duplicate search covers the folder.

**Score:** 3

#### What makes this deploy extra special

A vault that keeps its radar items as separate notes, sortable by product, verdict and date, no longer
needs its own settings file to work around the skill, and its topic pages stop growing past the split
threshold.

**Score:** 3

#### Pull Request

ai-radar: support a topic that is a folder with one note per item

Plugins: dkj-specialists-lifehub

[PR #5467](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5467)

---

### DEPLOY: fix/5457-golive-block-text-key-parity · 20261228-160135Z

The suite now fails when a text of the go-live block exists in only one of its two languages. Before, a key
added to the Dutch table and forgotten in the English one (or the other way round) would have rendered as an
empty paragraph on a colleague's Asana card, with nothing red. The two tables are in sync today, so this
prevents a failure that has not happened yet.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

golive-block-rules: a test holds the nl and en block-text tables to the same keys

[PR #5462](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5462)

---

### DEPLOY: fix/5447-update-branch-unreadable-answer · 20261228-155430Z

`ship-pr` no longer refuses a healthy pull request when GitHub's answer to `update-branch` arrives
cut off (`unexpected end of JSON input`). It reads the PR's head again: a head that moved means the
forward was accepted, and an unmoved one is asked again, up to three times, before the refusal it
made before (#5447). A conflict or a permission error still refuses at once.

**Score:** 2

#### What makes this deploy extra special

A truncated answer from GitHub no longer labels a green PR `merge-on-green-refused`, so the
merge-on-green sweep stops skipping it until somebody intervenes by hand.

**Score:** 2

#### Pull Request

ship-pr: an unreadable update-branch answer is re-read, not refused

Plugins: dkj-repo-workflow

[PR #5456](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5456)

---

### DEPLOY: fix/5452-not-now-retracts-decision · 20261228-154836Z

`claim-issue -Candidates` no longer reads a withdrawn decision as an answer: a `Not now (` record posted after a
`Decision (` comment on an `awaiting-decision-*` issue keeps the issue parked, where it used to read `stale-park`
and print the lines that unpark it, handing a sweep work the owner had just withdrawn
([#5452](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5452)). A later decision unparks it again.

**Score:** 2

#### What makes this deploy extra special

A sweep no longer offers to unpark an issue whose decision was taken back; noticed only where that happened.

**Score:** 2

#### Pull Request

claim-issue -Candidates: a Not now record after a decision retracts it

Plugins: dkj-repo-workflow

[PR #5455](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5455)

---

### DEPLOY: fix/5442-takeover-parked-freshness · 20261228-154126Z

`claim-issue -Tag -TakeOver -Parked` (the step `github-issues-sweep-reviews` runs) no longer trusts a review label
alone: where the branch on origin carries a commit newer than the latest review-park comment, the builder came back
after parking, and the take-over is refused with both ages named
([#5442](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5442)). Otherwise the `[take-over]` line prints the
park's age and the last commit's; where either cannot be read, the label is trusted as before and a line says why.

**Score:** 2

#### What makes this deploy extra special

A review sweep can no longer take over a colleague's branch they had quietly resumed; noticed only on the day it
refuses.

**Score:** 2

#### Pull Request

claim-issue -TakeOver -Parked refuses a branch pushed after its review park

Plugins: dkj-repo-workflow

[PR #5453](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5453)

---

### DEPLOY: fix/5439-reopened-after-merge · 20261228-153714Z

The store session check's finding 5 now reads an Asana-linked issue's timeline before calling it a forgotten close. An issue reopened after its `-NoResolves` PR merged is in a new round and is no longer reported. A timeline it cannot read leaves the finding out too, because that finding carries the auto-repair tail and closes an issue.

**Score:** 2

#### What makes this deploy extra special

A store issue reopened for a rejection round is no longer flagged at session start as one to close. Before, a session following that line would have closed it as completed and told the requester their rejected work was back in review.

**Score:** 3

#### Pull Request

closed-message-sessioncheck: an issue reopened after its -NoResolves PR merged is not reported as 'close it'

Plugins: dkj-repo-workflow-bwj

[PR #5443](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5443)

---

### DEPLOY: fix/5150-new-port-owner-diagnosis · 20261228-152253Z

The dev-preview suite's restart assert (`and a new process holds the product port`) failed three times on CI
without saying which of its three conditions failed, and its last failure turned a merge batch of five pull
requests red ([#5150](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5150)). The test now re-reads the
port's owners for up to 10 s while the CIM read has not yet settled on one new owner, and the assert names the
owners before and after, so a real recurrence is diagnosable from the log.

**Score:** 2

#### What makes this deploy extra special

N/A: a test-only change; nothing a user of the plugins runs changes.

**Score:** N/A

#### Pull Request

dev-preview test: the restart's new-owner assert settles and names what it saw

[PR #5450](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5450)

---

### DEPLOY: feat/robot-requester-owns-result · 20261228-144511Z

The Asana robot now merges a visible result into the trunk by itself, in every store repo, instead of
parking it for the owner unless the repo's facts rule granted a standing permission (#5374). Its
requester is taken to be no developer without a GitHub account, so it never shows them a preview to
approve and never asks whether something may merge: once the card says `shipped`, the requester looks at
the result as soon as possible and comments on the card when it does not work. The status `parked for
review` is gone; a pull request the round leaves open (a trunk that deploys to production, a required
review) reads `waiting on development: <reason>`. The constitution names the robot as the carve-out from
the visible-result rule, and `robot-machine` carries the rule in full. A store's facts rule that grants
the robot the standing permission is no longer read, and can be removed.

**Score:** 3

#### What makes this deploy extra special

A store running the robot gets its colleagues' visible changes merged without the owner's look, so a
round no longer stalls while the owner is away. The owner's check before the merge is gone; the
requester's look after the merge and the release step before live are what remain.

**Score:** 4

#### Pull Request

The robot takes full control and the requester owns the result

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5464](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5464)

---

### DEPLOY: fix/5435-open-issues-visible-to-person · 20261228-143214Z

The open-issues session check now reads the issues this account opened **or is assigned to**, and prints
one `[STALE]` line per issue with no activity for three days or more. When there is one, the hook shows
the person those issues (number, age, title; at most five, then a count) instead of telling only the
model. When nothing is that old, nothing is shown.

**Score:** 2

#### What makes this deploy extra special

At the start of a session you now see your own issues that have sat untouched for days, by number and
title, so they no longer stay open for a week without you knowing.

**Score:** 2

#### Pull Request

open-issues-sessioncheck: show the person their stale issues, by number, title and age

Plugins: dkj-repo-workflow

[PR #5441](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5441)

---

### DEPLOY: fix/5451-robot-extension-no-preview-route · 20261228-141539Z

The robot's round in a store repo no longer parks a finished app or checkout extension change for the
owner. A change like that has no theme preview, so `push-preview` had nothing to push, and the round
handed it to the owner to review locally. It now ships it the way it ships a change nobody sees, and the
go-live block takes a new form, `build-golive-block.ps1 -NoPreview`. That form says there is no preview,
names the release-day app deploy as the moment customers see it, carries any step that turns it on, and
asks for the look after the release. Before this, `-Post` refused a block with no link (#5084).

**Score:** 3

#### What makes this deploy extra special

A store that runs the robot gets its app and checkout extension requests built and shipped while the
owner is away. Before, every such round ended with the owner reviewing it on a laptop. The requester's
look now comes after the release, which is where the store's own facts already put it.

**Score:** 3

#### Pull Request

The robot ships an app or checkout extension change it cannot preview, instead of parking it for the owner

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5459](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5459)

---

### DEPLOY: fix/5426-go-live-cut-in-trunk-worktree · 20261228-140232Z

`go-live` now runs the cut, notify and sweep steps on the trunk even when the checkout has moved off it
during the run. When the checkout is on another branch or a detached HEAD, those steps run in a temporary
worktree on the trunk, which go-live creates and removes itself, and the checkout is left alone.

**Score:** 2

#### What makes this deploy extra special

A second session that switches the store checkout to another branch during a release no longer leaves the
release live and uncut. Before, recovering took a manual `git worktree add` and a `-ResumeFrom cut` run.

**Score:** 2

#### Pull Request

go-live runs cut, notify and sweep on the trunk, in a worktree when the checkout has moved

Plugins: dkj-repo-workflow-bwj

[PR #5433](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5433)

---

### DEPLOY: fix/5436-vault-move-long-paths · 20261228-134844Z

`vault-move` now moves and rewrites notes whose path is longer than 260 characters under Windows
PowerShell 5.1. Before, such a note made every move fail during the scan, the dry run included, and a
folder move that made a path that long stopped halfway with the folder moved and only part of the
links rewritten.

**Score:** 3

#### What makes this deploy extra special

A deep vault with long reference titles can be reorganised again: a move no longer leaves dead links
behind when a path crosses 260 characters.

**Score:** 3

#### Pull Request

lifehub: vault-move reads and writes notes past 260 characters

Plugins: dkj-specialists-lifehub

[PR #5440](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5440)

---

### DEPLOY: fix/5449-rerun-red-batch-once · 20261228-133554Z

A merge batch that goes red now gets its failed jobs re-run once before it is given up, so a suite that
flakes once no longer sends up to eight armed PRs back to a full CI run each. A batch red for a real reason is still
refused, one partial CI run later.

**Score:** 3

#### What makes this deploy extra special

N/A: merge batches are built only in this repo's own CI, so no consumer runs this path.

**Score:** N/A

#### Pull Request

merge-on-green: a red batch gets its failed jobs re-run once before it is given up

Plugins: dkj-repo-workflow

[PR #5454](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5454)

---

### DEPLOY: fix/5419-trunk-count-diagnosis · 20261228-132232Z

When the trunk sync cannot count the commits between the trunk and origin, its message now says why:
git's exit code, a timeout or a short read, and git's own first line.

**Score:** 1

#### What makes this deploy extra special

Prevents nothing yet on its own: it makes an intermittent "could not count the commits" failure (seen
three times on CI) diagnosable on its next occurrence, instead of a re-run.

**Score:** 1

#### Pull Request

trunk-sync: a failed commit count says why

Plugins: dkj-repo-workflow

[PR #5438](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5438)

---

### DEPLOY: feat/5430-sibling-folders-collapse · 20261228-131838Z

Sibling folders in a vault either all expand in the file explorer or all stay collapsed, and
`vault-check` judges such a group as a whole.

**Score:** 2

#### What makes this deploy extra special

Where an endpoint folder sits beside folders that are not endpoints, your vault no longer has to collapse
it on its own. The siblings all expand or all stay collapsed, and `vault-check` stops calling that
missing or stale. It reports `endpoint-snippet-mixed` for a group your snippet lists only halfway. The
folders at your vault's top level may still mix.

**Score:** 2

#### Pull Request

lifehub: sibling folders all expand or all stay collapsed

Plugins: dkj-specialists-lifehub

[PR #5432](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5432)

---

### DEPLOY: feat/5412-dossier-audit-structure · 20261228-130439Z

`dossier-audit` reports two structure signals: too many chapters at one level, and a status chapter
older than the note's newest log line. It also reads Logbook lines written in a callout with a bold date.

**Score:** 2

#### What makes this deploy extra special

Give `dossier-audit` a chapter limit and the word your hub uses for its status chapter, and it names
the notes that grew too many chapters side by side and the status chapters the log has overtaken. Your
hub's month names let it read a date written in words. Where your Logbook sits in a callout, the
waiting-status age now works for those notes too. Without the new settings nothing changes.

**Score:** 2

#### Pull Request

dossier-audit reports chapters at one level and a stale status chapter

Plugins: dkj-specialists-lifehub

[PR #5429](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5429)

---

### DEPLOY: fix/5444-batch-pending-while-ci-runs · 20261228-124736Z

The merge-on-green batch lap now waits while CI is still running on a batch instead of calling it red
before `lint-en-tests` registers, so a green batch certifies its members and they merge without a CI lap
each. Before, every batch was dropped and armed PRs merged one at a time, about one every 15 to 25 minutes.

**Score:** 4

#### What makes this deploy extra special

N/A: the batch sweep (`build-merge-batch.ps1`) runs only in this repo's own CI, so no consumer runs it.

**Score:** N/A

#### Pull Request

merge-on-green: a batch stays pending while its CI is still running

Plugins: dkj-repo-workflow

[PR #5445](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5445)

---

### DEPLOY: feat/5437-interactive-park-review-label · 20261228-123218Z

An ordinary session can now park its own branch for a look the way a sweep does:
`claim-issue <n> -Park awaiting-review-dev -Reason "<what to look at> -- <the URL>"`, without `-Tag`, adds the
review label and a dated `Parked by @<account>: waiting on ...` comment on the session's own assignee claim. Before
this only a sweep's step 5 set a review label, so a finished branch with a preview read on the tracker as one still
being built. `-TakeOver -Parked`, the reviews sweep's step, now also moves such an untagged branch when a co-owner
wrote it and the label stands. The preview handover, the park page and the Asana in-progress sweep name the step.

**Score:** 3

#### What makes this deploy extra special

A developer who parks work for the owner's look outside a sweep gets one command that makes the issue read as waiting in every list, and the owner's approval sweep can ship it whoever built it.

**Score:** 3

#### Pull Request

An interactive park for the owner's look sets awaiting-review-dev, so a waiting issue no longer reads as unstarted

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5446](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5446)

---

### DEPLOY: feat/5428-sibling-folder-icons · 20261228-121020Z

Ian's manual now says that sibling folders in a vault either all have an icon or none have one, the
vault root's own folders excepted.

**Score:** 2

#### What makes this deploy extra special

When a session adds a folder beside others in your vault, it now matches their icons. If the others
have an icon, so does the new one, and if they have none, the new one gets none. No folder stands out
as if it mattered more. The folders directly in the vault root may still mix.

**Score:** 2

#### Pull Request

lifehub: sibling folders all have an icon or none

Plugins: dkj-specialists-lifehub

[PR #5431](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5431)

---

### DEPLOY: feat/5410-task-status-property · 20261228-113543Z

The life hub task skills accept one status property (`Open`, `Done`, `Not planned`) in place of the done
checkbox, so a hub can keep its task cards the way it keeps its issues.

**Score:** 2

#### What makes this deploy extra special

Name a status property and its three values in your Tasks settings, and `task-phases`, `close-tasks`,
`someday-round`, `inbox-sync` and `agenda-sync` read a card as open or closed by that status alone. You
still set `Done` yourself; `someday-round` sets `Not planned` when you send a card to its dossier, and
under `finished card: stays`, `close-tasks` fills the completion date and writes the closing log for both. Without the setting nothing
changes, and a settings file that maps this per skill can drop that bridge.

**Score:** 2

#### Pull Request

lifehub task skills: one status property (Open, Done, Not planned) as the alternative to a done checkbox

Plugins: dkj-specialists-lifehub

[PR #5423](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5423)

---

### DEPLOY: fix/5411-update-case-variant-beside-exact · 20261228-112408Z

`update-plugins` now updates a checkout's plugins under every spelling of its path the install records hold. Where a
checkout has project records under both its exact path and a spelling that differs only in letter case, the second
set used to stay on the old version while the run reported `0 failed`. Now it is updated from its own spelling, and
a record still behind afterwards is a `[STUCK]` line with the repair, and counts as a failure.

**Score:** 2

#### What makes this deploy extra special

A session started from the other spelling of a folder no longer quietly loads last release's plugins after
`update-plugins -AllCheckouts` said everything moved.

**Score:** 2

#### Pull Request

update-plugins: a case-spelled record beside the exact one is updated too, and judged

Plugins: dkj-repo-workflow

[PR #5422](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5422)

---

### DEPLOY: docs/5421-connected-mode-no-sync-log · 20261228-104219Z

The sync-log page no longer asks a Git-connected store for a sync-log entry that nothing writes. In that mode the
Shopify bot's commits on the deploy branch and the back-flow PR are the record, and the store keeps its
`SYNC-LOG.md` as history from the cutover, with a line at its top saying from which date.

**Score:** 2

#### What makes this deploy extra special

A store moving to the connected mode is no longer told to keep a log that stops being filled.

**Score:** 2

#### Pull Request

SYNC-LOG-portable: a Git-connected store owes no sync-log entry; the bot commits and the back-flow PR are the record

Plugins: dkj-repo-workflow-bwj

[PR #5425](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5425)

---

### DEPLOY: feat/5420-vault-reorg-sync-rule · 20261228-103442Z

Ian's manual and the `vault-move` skill now say how to reorganise a vault kept in step by Obsidian Sync
without Sync bringing the old paths back.

**Score:** 2

#### What makes this deploy extra special

If you sync your vault with Obsidian Sync, a folder move now waits until Sync has finished on every
device, and runs while Obsidian is open. Otherwise a device that still has the old layout writes it
back as stale copies. After a device has been away, the session also waits for Sync to finish before
it reads the vault. A note that has just arrived keeps its old creation time, so a "created today"
check finds nothing.

**Score:** 2

#### Pull Request

lifehub: a vault reorganisation waits for Obsidian Sync on every device

Plugins: dkj-specialists-lifehub

[PR #5424](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5424)

---

### DEPLOY: fix/5427-post-promotion-ancestor-rule · 20261228-101021Z

`cut-release` and `notify-live` now put an entry merged after the promoted commit under 'Not live yet',
even when it changes a theme file the promoted range made live. Before, the per-path live-push record read
such an entry as live, so following the cut's own `git merge --ff-only origin/main` remedy after a promotion
over-reported the release.

**Score:** 2

#### What makes this deploy extra special

In a store that goes live by promotion, a PR merged after go-live no longer shows up as landed in the
release, and its Asana task is no longer told it is live. Fast-forwarding to origin before the cut is now
safe: those entries wait for the next release.

**Score:** 3

#### Pull Request

cut-release and notify-live: an entry merged after the promoted commit is not live, whatever its paths

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-shopify

[PR #5434](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5434)

---

### DEPLOY: feat/5409-closing-writes-no-delete · 20261228-094841Z

The five unattended lifehub routines (`agenda-sync`, `ai-radar`, `close-tasks`, `inbox-sync`,
`task-phases`) now write their closing step (state, log line, findings) with a plain file edit, never in
one command with a delete, and leave a temporary folder where it is. The rule sits on one shared page,
`agenda-sync/closing-writes.md`.

**Score:** 2

#### What makes this deploy extra special

A scheduled routine in your life hub no longer loses its log line and stays stuck on "busy" because a
cleanup in the same command waited for an approval nobody was there to give.

**Score:** 2

#### Pull Request

Unattended lifehub runs: the closing writes never share a command with a delete

Plugins: dkj-specialists-lifehub

[PR #5418](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5418)

---

### DEPLOY: feat/5408-one-card-per-matter · 20261228-093947Z

Two mails about one matter, sent in separate threads, now give one life hub task card instead of two.
`inbox-sync` and `inbox-sweep` compare a new mail with the open cards on the matter, add it to the card
that is already there, and keep both thread ids in its Mail ID.

**Score:** 3

#### What makes this deploy extra special

Your task list no longer fills up with pairs of cards for one order or one reminder. Where two cards
already exist on one matter, the runs name them in their report. Ian merges them on your word and moves
the duplicate to the trash instead of closing it.

**Score:** 3

#### Pull Request

lifehub inbox-sync: two mails about one matter give one card, not one card per thread

Plugins: dkj-specialists-lifehub

[PR #5417](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5417)

---

### DEPLOY: feat/5404-toc-above-lead · 20261228-093028Z

In a life hub, a note's table of contents now stands directly under its title, and the short lead paragraph
follows it. Ian writes new and edited notes in that order, and `obsidian-mine-audit` no longer reports a
chapter in that order as having no lead. A note without a table of contents keeps its lead directly under
the title.

**Score:** 3

#### What makes this deploy extra special

A chapter that still has its lead above the table of contents is now reported by `obsidian-mine-audit`
(*has text between the h1 and the 'Contents' callout*). Move the callout up to fix it; existing notes move
along when they are next edited.

**Score:** 2

#### Pull Request

Table of contents directly under the h1, above the lead

Plugins: dkj-specialists-lifehub

[PR #5416](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5416)

---

### DEPLOY: feat/5407-invitation-decide-card · 20261228-091948Z

`inbox-sync` and `inbox-sweep` make a mail that invites the owner (sign up, take part, attend) into a card
to decide on, titled `Besluit of ik ...`, rather than a card to carry out. Ian's manual carries the rule:
only the owner's yes makes it a carry-out card, and a card never states what the owner wants unless the
owner said so.

**Score:** 2

#### What makes this deploy extra special

In a life hub, an invitation in your mail no longer becomes a task that assumes you said yes. The card asks
you to decide, and it is done once you have chosen (and, on a yes, replied or signed up). A real order such
as paying or collecting something stays an ordinary task.

**Score:** 2

#### Pull Request

lifehub: an invitation in the mail becomes a card to decide on

Plugins: dkj-specialists-lifehub

[PR #5414](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5414)

---

### DEPLOY: feat/5406-writing-structure-block · 20261228-090522Z

Ian, Auden, Edith and Tessa now share one set of six questions for judging a longer text's structure, asked before
writing and again after extending it: who reads it, what comes first, one question and one kind of text per chapter,
chapters that belong at the same level, statements still true and stated once, and what can go. A small table gives
the answers per form (encyclopedic page, biography chapter, page about one thing, report). Fiction and lyrics fall
outside it.

**Score:** 3

#### What makes this deploy extra special

A note can meet every rule on its parts and still read as a mess. These specialists now check the structure itself,
and the copy editor reports a failed question as a finding.

**Score:** 2

#### Pull Request

Shared writing-structure questions for Ian, Auden, Edith and Tessa

Plugins: dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-lifehub

[PR #5415](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5415)

---

### DEPLOY: feat/5405-owner-possessive-task-title · 20261228-084418Z

Life hub task titles put a date last, after a comma (`Verstuur de BTW-aangifte, Q4 2026`), so a period
no longer reads as the time to act. A hub can also set `owner possessive: yes` in its Tasks settings to
have every card name the owner's own thing with *mijn* after the verb.

**Score:** 2

#### What makes this deploy extra special

Cards that `inbox-sync`, `inbox-sweep` and Ian write now end on their period (`Haal de medicatie op bij
de apotheek, DEC 2026`), and a recurring copy keeps that comma. Add `owner possessive: yes` to your Tasks
settings if your hub names what is yours with *mijn*; without it, nothing else changes.

**Score:** 2

#### Pull Request

lifehub: a task title names the owner's own with 'mijn' after the verb, and its date last

Plugins: dkj-specialists-lifehub

[PR #5413](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5413)

---

### DEPLOY: fix/5399-pin-branch-in-flight · 20261224-151042Z

`update-plugins` no longer fails on an Asana scripts pin that another machine is shipping at that moment. Step 2b
reads how old the branch on origin is before it judges a branch without a pull request.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store, updating on two machines right after a release no longer turns one run red, and no longer
advises you to ship or delete the branch the other run is using. A pin branch without a pull request, pushed
under 30 minutes ago from elsewhere, is reported as probably shipping and skipped. An older one, or one your own
checkout parked, still fails with the way to finish it.

**Score:** 2

#### Pull Request

update-plugins no longer fails a scripts pin another run is shipping

Plugins: dkj-repo-workflow

[PR #5403](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5403)

---

### DEPLOY: feat/5397-six-skills-manual-only · 20261224-145933Z

Six skills with no recorded use in a month are out of the session listing, so their descriptions no longer cost
context in every session: `check-fanout`, `check-policy-drift`, `measure-closeouts`, `build-backlog-page`,
`live-direct-writes` and `measure-buybox`. The orchestrator's manual now names the `check-fanout` script, because
a session can no longer see that skill.

**Score:** 2

#### What makes this deploy extra special

Claude no longer starts these six skills by itself. Type the slash command to use one, for example
`/dkj-repo-workflow:check-policy-drift` or `/dkj-specialists-shopify:measure-buybox`. Their scripts are unchanged,
and so is a scheduled `live-direct-writes` workflow.

**Score:** 2

#### Pull Request

Six skills nobody triggered become manual-only

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-alpha, dkj-specialists-shopify

[PR #5402](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5402)

---

### DEPLOY: fix/5396-trunk-notice-store-signal · 20261224-144440Z

The trunk notice now names `new-branch` in this repo, which enables the BWJ extension for its ticket chapter
alone. It named `start-task`, the store layer, which refuses on a machine without a Shopify CLI.

**Score:** 2

#### What makes this deploy extra special

A repo that enables `dkj-repo-workflow-bwj` without owning a store, and says so with `Get-ShopifyRepoHasNoStore`
in its `scripts/repo-config.ps1`, is now pointed at `dkj-repo-workflow:new-branch` when a prompt starts on the
trunk. Store repos keep `start-task` and need to do nothing.

**Score:** 1

#### Pull Request

The trunk notice names start-task only in a repo that has a store

Plugins: dkj-repo-workflow

[PR #5401](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5401)

---

### DEPLOY: docs/5395-trim-where-this-runs · 20261224-142916Z

The always-on roster page no longer spends a full paragraph on which hooks run where. It keeps one short
pointer to the adoption page and to the system administrator's lens, which already carried the facts. That
lens also named the wrong plugin for `roster-sessioncheck`: it ships with the developers team, not the core
team.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Trim 'Where this actually runs' from the always-on roster page

[PR #5400](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5400)

---

### DEPLOY: fix/remove-move-data-to-onedrive · 20261224-140636Z

The `move-data-to-onedrive` skill is gone. It was the former name of `move-data-to-cloud`, kept as a pointer
for one release after the rename in #4571, and it outstayed that by many. The developers team's plugin
description now says "a synced cloud folder" where it still named OneDrive alone.

**Score:** 1

#### What makes this deploy extra special

Typing `/move-data-to-onedrive` no longer works. Use `/move-data-to-cloud`, which does the same for OneDrive
and for any other synced folder.

**Score:** 2

#### Pull Request

Remove the expired move-data-to-onedrive alias skill

Plugins: dkj-specialists-developers

[PR #5398](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5398)

---

