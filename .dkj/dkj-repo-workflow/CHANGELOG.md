# Changelog

## [Unreleased]

**17 / 22 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5374-versioned-asana-robot · 20261221-151739Z

Inside this repo the robot's behaviour now has one versioned source instead of three hand-written copies
on one machine, which drifted apart and had to be edited by hand for each rule change (#5374).

**Score:** 3

#### What makes this deploy extra special

The `bwj-asana-sweep` scheduled task now works the way the robot actually runs: one card per run from
`1. Todo`, carrying a card on from where its issue, branch or pull request stands, and a new
`dkj-asana-robot` task does the same for cards tracked on a dkj-marketplace issue. A visible result merges
only in a store repo whose facts rule declares the owners' standing permission; elsewhere it is parked for
the owner. Who may hand the robot work is read from `robot-senders.txt` beside the cloud secrets file (`DKJ_SECRETS_FILE`'s folder, else `%OneDrive%\.dkj\`) on the
robot machine, and both rounds stop without it, so create that file before refreshing the placed copies
(see [the `scheduled-tasks` skill](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/SKILL.md)).

**Score:** 4

#### Pull Request

The Asana robot runs from versioned prompts: bwj-asana-sweep folds the hand-written store robot, and dkj-asana-robot serves dkj-marketplace

Plugins: dkj-repo-workflow

[PR #5380](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5380)

---

### DEPLOY: feat/5379-asana-plain-issue-ref · 20261221-151309Z

BWJ colleagues and management reading an Asana card no longer get a link that opens a 404 (#5379).
Every workflow message (created, waiting, closed, reopened, on hold, withdrawn, live) now names the
issue as plain text `owner/repo#n`. The card's `Tracked on GitHub:` first line is unchanged, because
`build-backlog-page` and `guard-asana-mirror` read it. `asana-closed-message` recognises an earlier
created comment in both the old linked form and the new form, so it posts no duplicate.

**Score:** 3

#### What makes this deploy extra special

Nothing beyond the change itself: it removes a dead link, and adds no new behaviour.

**Score:** N/A

#### Pull Request

Asana messages show the GitHub issue as plain text, not a link

Plugins: dkj-repo-workflow-bwj

[PR #5381](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5381)

---

### DEPLOY: feat/5375-wordcount-skip-trail · 20261221-145917Z

Inside this repo the change is one function and one switch in `count-words.ps1`, its lift into
`audit-dossiers.ps1`, and both suites.

**Score:** 2

#### What makes this deploy extra special

A dossier's word count no longer counts its trail, the list of linked log notes under its Log heading.
That list is navigation, and it grew with every log, measured at 12% of one dossier's count. The split
threshold now measures the prose it is meant for, and `dossier-audit`'s *oversized* finding uses the same
number (#5375).

**Score:** 3

#### Pull Request

dossier-wordcount can leave the trail section out of the count

Plugins: dkj-specialists-lifehub

[PR #5378](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5378)

---

### DEPLOY: feat/5372-robot-comments-no-github-links · 20261221-144639Z

The robot's result comment on an Asana card no longer carries a GitHub link (#5372).
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
`-Robot finished` refuses a github.com `-Link`, and
[`bwj-asana-sweep`](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/tasks/bwj-asana-sweep.md)
links only the preview. The colleagues and management who read the card cannot open the store repos, so
a pull request link was a 404 for them.

**Score:** 2

#### What makes this deploy extra special

A colleague reading a robot-built card sees the status line and, where there is one, a preview they can
open. There is no longer a link that opens a GitHub 404 page.

**Score:** 2

#### Pull Request

The robot's Asana result comment carries no GitHub link

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5377](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5377)

---

### DEPLOY: fix/5373-shop-admin-no-input · 20261221-142646Z

Inside this repo the change is the argument list and one call wrapper in `shop-admin.ps1` and its rules
lib, plus their tests.

**Score:** 2

#### What makes this deploy extra special

`shop-admin` works again on Shopify CLI 4.8.2, where every call failed with `Nonexistent flag: --no-input`
and `-AuthStatus` sent a person to re-authenticate a session that was there. It now asks for no input
through `SHOPIFY_FLAG_NO_INPUT`, which any CLI version accepts (#5373).

**Score:** 3

#### Pull Request

shop-admin passes --no-input through the environment, so Shopify CLI 4.8.2 no longer refuses it

Plugins: dkj-specialists-shopify

[PR #5376](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5376)

---

### DEPLOY: feat/5368-split-colour-property · 20261221-135812Z

A life hub may split the colour of its subject pages into two properties (#5368), for example `Colour (tense)`
and `Colour (calm)`, named in
[`settings-lookup.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md#the-colour-properties-names).
The open property keeps the colour the story began with at every tensity. The calm one is always its mirror and
is never picked separately. `obsidian-mine-audit` checks both through `-OpenColourProperty` and
`-SettlingColourProperty`, while a hub with one `Colour` field works as before.

**Score:** 3

#### What makes this deploy extra special

On a hub that split the field, the audit no longer reports a false colour finding on every page, and new pages
no longer get a stray `Colour` key.

**Score:** 3

#### Pull Request

A hub may split Colour into Colour (tense) and Colour (calm)

Plugins: dkj-specialists-lifehub

[PR #5371](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5371)

---

### DEPLOY: feat/5365-robot-rejection-round · 20261221-132734Z

Inside this repo the change is one early pass in `guard-issue-reopen.ps1`, one requirement in `check-robot-machine.ps1`, their tests, and the rejection-round procedure in three skills and the sweep's prompt.

**Score:** 2

#### What makes this deploy extra special

When a colleague comments on a card the robot already built and handed over that it still does not work, the robot's sweep now reads that comment in the review column, researches it, and reopens the card's own issue for a new round when a file in the store repo has to change. An explanation or an admin act reopens nothing, and the answer waits in the run's report. The robot machine needs `DKJ_ROBOT_MACHINE=1` for it, which `check-robot-machine` now requires (#5365).

**Score:** 3

#### Pull Request

Robot sweep: a colleague's rejection on a resolved card starts a new round

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5369](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5369)

---

### DEPLOY: fix/5363-asana-comment-form · 20261221-131642Z

`report-issue`'s Asana comments keep their link when composed from Windows PowerShell 5.1 (#5363).
`asana-comment-text.ps1 -Html -Form created|waiting|closed -IssueRef <owner>/<repo>#<n>` now writes the
three fixed forms itself, so the `href` quotes no longer travel through a native command line, where 5.1
dropped them and left html that Asana's `html_text` rejects.

**Score:** 3

#### What makes this deploy extra special

A colleague's Asana task gets its `created:` or `closed` comment with a working link, without a session
repairing the quotes by hand first.

**Score:** 2

#### Pull Request

asana-comment-text composes the fixed forms from the issue ref

Plugins: dkj-repo-workflow-bwj

[PR #5370](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5370)

---

### DEPLOY: docs/5364-tension-property-name · 20261221-125757Z

The intensity scale on a life hub's subject pages no longer has to be called `Tension` (#5364). A hub names
it through the `tension property` setting or a folder's `_rules.md` (`Tensity`, valued `tensity-1` to
`tensity-8`), declared once in
[`settings-lookup.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md#the-tension-propertys-name),
and Ian, Quinn and `tasks-to-dossier` then write and read that name. `obsidian-mine-audit` already took it as `-TensionProperty`.

**Score:** 3

#### What makes this deploy extra special

A hub that renamed the property stops getting a stray `Tension:` key on new pages, and its plans board no
longer misses pages written under the old name.

**Score:** 3

#### Pull Request

The tension property's name is a hub setting

Plugins: dkj-specialists-lifehub

[PR #5367](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5367)

---

### DEPLOY: docs/5362-chapter-page-no-subtitle · 20261221-124116Z

Ian's [manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) and
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)
no longer ask for a `Subtitle` on every dossier page (#5362). A page carries one only where a view or the
page above shows it, the test folder notes already had (#5214), and a page in the owner's chapter layer carries
none.

**Score:** 2

#### What makes this deploy extra special

A life hub's owner no longer sees Ian or another writer add a `Subtitle` back to each new chapter page that
nothing displays, so the hub's own schema and the plugin stop disagreeing.

**Score:** 2

#### Pull Request

A chapter-layer page carries no Subtitle

Plugins: dkj-specialists-lifehub

[PR #5366](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5366)

---

### DEPLOY: feat/5353-robot-claim-result-comments · 20261221-123344Z

The robot's working round, [`bwj-asana-sweep`](../../plugins/dkj-repo-workflow/skills/scheduled-tasks/tasks/bwj-asana-sweep.md),
now posts its own claim and result comments on each card it builds (#5353, step 2). It composes both with
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
`-Robot started|finished`, under the one header the workflow's other Asana messages use. A run skips a card
whose newest robot comment is a claim, whether that comment is in the new form or the old hand-written
`ROBOT STARTED` / `ROBOT RESULT` form.

**Score:** 3

#### What makes this deploy extra special

On a card the robot builds, management sees `Robot started on <machine>` and then one status line with
the PR or preview link, in the same voice as the workflow's own messages. No second automation voice and
no long result text. The hand-written robot tasks can go once `scheduled-tasks -Apply` has placed the new prompt.

**Score:** 2

#### Pull Request

The robot sweep posts its claim and result comments through the one header

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5360](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5360)

---

### DEPLOY: fix/3456-dev-preview-pages-url-flake · 20261221-122044Z

Prevents a failure that has happened three times on CI: a docs-only PR going red on the dev-preview suite because
the identity probe in one assert timed out at 500 ms on a slow shard. Only this repo's own test gate is touched.

**Score:** 1

#### What makes this deploy extra special

Nothing reaches the user of the plugins: the change is a test's wait, and the product's probe keeps its 500 ms.

**Score:** N/A

#### Pull Request

The dev-preview identity assert waits for /whoami instead of failing on a slow CI shard

[PR #5361](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5361)

---

### DEPLOY: docs/5354-quest-subagent-why-how · 20261221-113916Z

Quinn's subagent definition
([`specialist-04-35-subagent.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/subagents/specialist-04-35-subagent.md))
no longer says to write `Why` and `How` on a flat hub's subject page. #5322 removed those properties, and the
manuals already say so. The definition loads before the manual, so Quinn read the old instruction first (#5354).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix itself.

**Score:** N/A

#### Pull Request

Quinn's subagent def no longer puts Why and How on the subject page

Plugins: dkj-specialists-lifehub

[PR #5359](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5359)

---

### DEPLOY: feat/5353-asana-automation-header · 20261221-113330Z

The Asana automation header (`— Claude Code automation 🤖`) now has one source,
`Get-AsanaAutomationHeader` in [`asana-task-lib.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/lib/asana-task-lib.ps1).
Until now the closed message and the go-live block each composed it themselves, and `report-issue` had the
session type it out. A session now builds a comment with
[`asana-comment-text.ps1`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/scripts/task/asana-comment-text.ps1)
and passes the result to the Asana MCP unchanged (#5353, step 1). The comments read the same as before.
Within this repo it is housekeeping that keeps the copies from drifting apart.

**Score:** 2

#### What makes this deploy extra special

Nothing a colleague on the board will notice. Every Asana comment reads byte for byte as it did before.

**Score:** N/A

#### Pull Request

One source for the Asana automation header

Plugins: dkj-repo-workflow-bwj

[PR #5358](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5358)

---

### DEPLOY: fix/5350-noresolves-golive-check · 20261221-112947Z

Inside this repo: one new mirrored core lib, a predicate lifted out of the hook into the extension lib, step 0e and a receipt reason in `ship-pr`, and a new suite.

**Score:** 2

#### What makes this deploy extra special

A `ship-pr -NoResolves` run in a repo that enables `dkj-repo-workflow-bwj` now refuses to merge while the Asana-linked issue its branch is cut for has no go-live block for this round, even when no plugin hook is loaded: a robot task started in another folder, a terminal or CI used to merge it unchecked and leave the colleague's card without a closed message. And when a `-NoResolves` merge leaves that issue open, the receipt says `Do not clear: #<n> is still open` instead of `Session can be cleared` (#5350).

**Score:** 3

#### Pull Request

ship-pr holds a -NoResolves merge to the Asana-linked issue's go-live block itself, and says when the issue stays open

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5357](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5357)

---

### DEPLOY: feat/5351-robot-task-folder-check · 20261221-110444Z

Inside this repo the change is one new requirement in `check-robot-machine.ps1`, its tests and the
`robot-machine` page.

**Score:** 2

#### What makes this deploy extra special

A robot task registered without a folder ran with none of the plugins' guards, and every check passed.
`check-robot-machine` now reads the desktop app's task registry and reports each `bwj-asana-sweep` task
whose folder is not a store repo checkout as an `[ERROR]`, so whoever sets up or swaps the robot sees it
before an unguarded run happens (#5351).

**Score:** 3

#### Pull Request

check-robot-machine reads the robot's scheduled tasks and their folder

Plugins: dkj-repo-workflow

[PR #5356](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5356)

---

### DEPLOY: feat/5352-tension-raise-and-spread · 20261221-104754Z

Inside this repo the change is a new report-only mode of `audit-mine.ps1` with its tests, the rule section on the `obsidian-mine-audit` skill page, and one pointer each in two manuals and five writer skills.

**Score:** 2

#### What makes this deploy extra special

A life hub's chapter pages now move on the Tension scale by themselves. Every writer that adds content about a chapter (a new log whose trail line lands on it included) sets that chapter to `tension-8`, and the other chapters cascade down so that each level holds at most an eighth of the pages. The page that drops is the one whose newest trail line is oldest. The owner no longer lowers Tension by hand, but still picks every colour that a crossing of the threshold asks for, in the same turn. `obsidian-mine-audit -Raise` prints the plan to apply, and its folder run reports a level that has drifted past its share (#5352).

**Score:** 4

#### Pull Request

Lifehub: a content edit raises a chapter's Tension to the top, and the levels stay evenly spread

Plugins: dkj-specialists-lifehub

[PR #5355](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5355)

---

### DEPLOY: docs/5345-go-live-resume-marker · 20261221-093604Z

The go-live skill page now says that the resume line go-live prints after a stop needs the person's
live-push marker added before it runs. `guard-live-theme` refuses it without one, and the old wording,
"without the marker", read as though the line ran as printed (#5345).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the wording fix.

**Score:** N/A

#### Pull Request

go-live: the resume line is the person's to mark, as the guard requires

Plugins: dkj-repo-workflow-bwj

[PR #5349](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5349)

---

### DEPLOY: feat/5344-asana-token-check · 20261221-092229Z

Inside this repo the change is one rule in `go-live-rules.ps1`, two call sites and their tests.

**Score:** 2

#### What makes this deploy extra special

A store whose releases tell Asana cards learns days ahead, from `prepare-release`, that `ASANA_PAT` is not set, as a `BLOCKER` beside the release-notes login. On the day, `go-live` refuses before the promotion instead of reaching `notify-live` with the release already live and cut and leaving the cards untold (#5344).

**Score:** 3

#### Pull Request

prepare-release and go-live check ASANA_PAT before release day needs it

Plugins: dkj-repo-workflow-bwj

[PR #5348](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5348)

---

### DEPLOY: fix/5343-app-install-check · 20261221-090651Z

Inside this repo the change is one rule in `go-live-rules.ps1`, two call sites and their tests.

**Score:** 2

#### What makes this deploy extra special

A store with a Shopify app learns days ahead, from `prepare-release`, that the app's dependencies are not installed. On the day, `go-live -AppDeploy` refuses before the promotion instead of failing `shopify app deploy` with a misleading `@shopify/ui-extensions` version error after the theme is already live. The fix it names is `npm ci` in the app root (#5343).

**Score:** 3

#### Pull Request

prepare-release and go-live check the app's dependencies are installed before the app deploy

Plugins: dkj-repo-workflow-bwj

[PR #5347](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5347)

---

### DEPLOY: feat/5171-robot-checkout-requirement · 20261221-084625Z

`check-robot-machine` now checks each store repo checkout the robot works in: present, clean, on its trunk, with both plugins installed for its path. That was the last requirement the robot plan listed that the check did not read.

**Score:** 2

#### What makes this deploy extra special

Whoever sets up the robot machine sees in one run which store repo checkout would make the twice-daily sweep stop, instead of finding out from a sweep report.

**Score:** 2

#### Pull Request

Robot machine check: require a clean checkout of each store repo

Plugins: dkj-repo-workflow

[PR #5346](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5346)

---

### DEPLOY: feat/retire-publish-to-business · 20261220-145313Z

The business marketplace is retired outright (owner's decision, December 20, 2026, following #5034, which
had emptied its target and left the rest dormant). `publish-to-business.ps1`, its suite and both seams
are gone, and the `cut-release` checklist no longer has a Block 3. CI loses a 52-second suite.

**Score:** 2

#### What makes this deploy extra special

The `cut-release` checklist a consumer walks loses a block about publishing to a business repo, which no
consumer could use: the script was never shipped in the plugin.

**Score:** 1

#### Pull Request

Retire publish-to-business and its seams

Plugins: dkj-repo-workflow, dkj-specialists-developers

[PR #5342](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5342)

---

