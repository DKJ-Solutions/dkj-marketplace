# Changelog

## [Unreleased]

**20 / 30 minor entries** <!-- pending-tally -->

### DEPLOY: feat/5151-shop-admin-via-store-execute · 20261215-120046Z

A Shopify store repo now reaches its own store's Admin API through a new `shop-admin` skill, which runs `shopify store execute` against the store the repo's own config names, instead of through the claude.ai Shopify connector. `shopify store auth` keeps a session per store, so two store repos worked side by side no longer log each other out or wait for a person's `/mcp` switch. A person authenticates once per store per machine: `-AuthCommand -Scopes <list>` prints the line, and the staff permission *Apps and channels > Manage and install apps and channels* is needed on the store. A write needs `-AllowMutations`. The live-theme guard judges every call, so a `themePublish` or a live theme write is refused here, as it is when typed; the connector never met that guard. `carry-theme-translations` now runs on this route, and `check-shop-connector` is kept only for a session without the Shopify CLI.

**Score:** 3

#### What makes this deploy extra special

A session in one store repo can call the Admin API without anyone switching the connector away from the other store, which was the owner's wait each time the two repos alternated.

**Score:** 3

#### Pull Request

Route the BWJ Shopify skills' Admin calls through shopify store execute

Plugins: dkj-specialists-shopify

[PR #5153](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5153)

---

### DEPLOY: fix/5126-one-trusted-block-verdict · 20261215-114940Z

The `asana-closed-message` workflow judges a go-live block in one place for both of its closes (#5126). The
close after a `-NoResolves` merge and the closed message share one trust check and one reopen check, so
they can no longer disagree about whether an issue carries this round's block. The merged run now also
logs a repo permission or reopen time it could not read, as the closed message already did.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

One trusted-block judgement for both closes of asana-closed-message

Plugins: dkj-repo-workflow-bwj

[PR #5152](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5152)

---

### DEPLOY: feat/5120-secret-scan-base-ref · 20261215-112525Z

In this repo's CI, the `secrets` job now runs the trunk's copy of the scan: the gitleaks pin, `check-secrets.ps1`, `secret-scan-lib.ps1`, `Get-SecretScanAllowlist` and `.gitleaksignore` all come from a worktree of `origin/main`. Before this, a branch could loosen its own scan with an allowlist entry or a fingerprint and still pass. `check-secrets.ps1` gains `-TrustedRoot` for this. Everywhere, locally too, the scan now reads `git log -p --text`, because before this a committed `.gitattributes` marking a file `-diff` hid its content from gitleaks. Two things still come from the branch and stay with the reviewer: the workflow file and inline `gitleaks:allow` comments.

**Score:** 2

#### What makes this deploy extra special

A consumer's local gate now sees through a `-diff` attribute, which was a quiet hole in its secret scan. A consumer that wants the same guarantee in its own CI can now pass `-TrustedRoot`, and the open-pr skill describes how.

**Score:** 2

#### Pull Request

CI secret scan reads its trusted half from the base ref

Plugins: dkj-repo-workflow

[PR #5149](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5149)

---

### DEPLOY: fix/5122-noresolves-ship-needs-golive-block · 20261215-111434Z

An Asana-linked issue that ships with `-NoResolves` can no longer merge without its go-live block, and it
no longer stays open after the merge (#5122). `guard-stale-paste-block` refuses a `ship-pr -NoResolves` run
that can merge while the issue its branch is cut for has no block for this round, and names the way through:
open the PR, post the block, ship again. After the merge, the `asana-closed-message` workflow's new
`close-after-merge` job closes the issue as completed and posts the closed message itself. It leaves the
issue open where another open pull request is still cut for it or no trusted block is on it, and the
session check still names it then. A store takes the close by moving its scripts pin to this release and
taking the template again.

**Score:** 2

#### What makes this deploy extra special

The colleague who asked for the work hears the result on their Asana task the moment it merges, instead of
whenever a developer notices the issue was left open.

**Score:** 2

#### Pull Request

A -NoResolves ship of an Asana-linked issue needs its go-live block, and the merge closes it

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #5145](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5145)

---

### DEPLOY: fix/5134-ratchet-runs-on-empty-seam · 20261215-104446Z

The lint gate (`open-pr`, `ship-pr -GatesOnly`) and `live-preflight` now start the quality ratchet on every run, also when `Get-QualityRatchets` is empty or not defined at all. Dropping the last ratchet without a `-Drop -Reason` tombstone therefore fails those gates as it already failed the script itself (#5131). Previously it passed them silently. A repo that declares no ratchet pays about one second per gate run, and is still never failed for an older plugin copy that lacks the script.

A consumer's maintainer only notices this when they drop their last ratchet without a tombstone, which is exactly the case that used to slip through. It prevents a failure that has not been seen in practice.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Quality ratchet: open-pr and live-preflight start the ratchet when the seam is empty

Plugins: dkj-repo-workflow, dkj-specialists-shopify

[PR #5148](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5148)

---

### DEPLOY: feat/5143-shop-connector-standing-switch · 20261215-093758Z

`check-shop-connector` gets a **standing switch approval**. A store repo whose `scripts/repo-config.ps1`
answers `Get-ShopifyConnectorAutoSwitch` with `$true` lets the session call `switch-shop` itself when the
Shopify connector is bound to the other store, and asks the person only for the `/mcp` re-authentication,
where they pick this repo's store; the session then runs the check again and goes on only on a match.
Unanswered, a mismatch still waits for a yes. The mismatch message now describes the switch correctly:
`switch-shop` takes no store argument and comes **before** `/mcp`, where the store is chosen
([#5143](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5143),
[#5142](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5142)).

Tier 1: the skill text, its README row and the manual change, and the Shopify plugin documents a new
optional seam. No script or gate is touched.
**Score:** 2

#### What makes this deploy extra special

For someone working two Shopify stores side by side, a connector bound to the wrong store no longer
costs a round trip for permission: one line in each store repo's config, and the only thing left on a
mismatch is the `/mcp` login. Unanswered, nothing changes.
**Score:** 3

#### Pull Request

check-shop-connector switches by itself where the repo carries a standing approval

Plugins: dkj-specialists-shopify

[PR #5147](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5147)

---

### DEPLOY: fix/5139-source-workflow-pins-main · 20261215-092342Z

This repo's own `asana-closed-message` workflow now loads the shared scripts from `main` rather than the last release, so a `bwj` issue that gains its Asana link no longer fails parameter binding on the `linked` event. `move-scripts-pin` leaves a `main` pin alone in the plugin's source repo only, so a plugin update does not undo this.

The failure was live: every run of that workflow that resolved to `linked` failed until now.

**Score:** 3

#### What makes this deploy extra special

A store's workflows are untouched: there `main` is still the fallback for an unread release, and `move-scripts-pin` still moves it to a release.

**Score:** N/A

#### Pull Request

this repo's asana-closed-message workflow runs the trunk's scripts, not the last release's (#5139)

Plugins: dkj-repo-workflow-bwj

[PR #5146](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5146)

---

### DEPLOY: feat/5138-sessioncheck-auto-repair · 20261215-091055Z

A session-check `[ERROR]` can now end in `(auto-repair)`: a mechanical repair the session makes in its first turn without being asked, beside the first assignment. The summary line at session start says how many of the errors Claude will repair, and names the ones that need you first ([#5138](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5138)). `dkj-repo-workflow-bwj`'s closed-message check marks its card, label and go-live findings that way. A repair the safety rules keep for the owner never carries the tail.

Every person who opens a session sees it, at almost every start.
**Score:** 2

#### What makes this deploy extra special

You no longer have to ask "fix the session-check errors" before starting work. What is left for you are the errors that need your judgement.
**Score:** 2

#### Pull Request

Session start repairs the session-check errors it can

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #5141](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5141)

---

### DEPLOY: fix/5137-pinned-template-baseline · 20261215-090000Z

A store whose Asana workflow is the template of the release it pins no longer gets an `[ERROR]` saying it differs from the template, when the installed plugin carries a template change no release has shipped yet. `closed-message-sessioncheck` now holds such a copy to the template at its own pin ([#5137](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5137)); taking the newer template, as the error asked, would have handed the pinned script an event it rejects.

**Score:** 2

#### What makes this deploy extra special

The error's own remedy would have broken the store's Asana messages, so the false alarm is gone before anyone follows it.

**Score:** 2

#### Pull Request

closed-message-sessioncheck: a consumer is held to the template at its own pin

Plugins: dkj-repo-workflow-bwj

[PR #5140](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5140)

---

### DEPLOY: fix/5112-retry-transient-gh-in-closed-message · 20261215-084554Z

The Asana CI scripts now try a `gh` call again when GitHub answers with a server error or the
connection drops, and give up only when it keeps failing. Before this, one HTTP 503 on the comment
read told the Asana task "the result message follows" and labelled the issue `result-owed`, while the
go-live block was on the issue all along (#5112). `Invoke-GhCapture` now lives once, in
`gh-capture-lib.ps1`, instead of in three copies.

**Score:** 2

#### What makes this deploy extra special

A colleague on a store's Asana board gets the go-live block when an issue closes, instead of a promise
of a message that never comes, on the day GitHub has a hiccup.

**Score:** 2

#### Pull Request

asana-closed-message retries a transient gh failure

Plugins: dkj-repo-workflow-bwj

[PR #5113](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5113)

---

### DEPLOY: feat/5133-fresh-wake-waits · 20261215-082859Z

A scheduled lifehub run (`agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`, `ai-radar`) that
starts less than 15 minutes after the computer booted or woke now **waits** until it has been awake 15
minutes and then takes its turn, instead of skipping it ([#5133](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5133)).
A task missed during sleep fires right at the wake, so the skip stopped every scheduled run.

**Score:** 2

#### What makes this deploy extra special

Every scheduled hub routine had stopped running since 8.14.0; this brings them back.

**Score:** 3

#### Pull Request

A scheduled lifehub run waits out a fresh wake instead of skipping

Plugins: dkj-specialists-lifehub

[PR #5136](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5136)

---

### DEPLOY: feat/5131-ratchet-dropped-check · 20261215-082240Z

Removing a check from `Get-QualityRatchets` no longer drops its ceiling silently. `check-quality-ratchet.ps1` fails on a trunk baseline that no declared ratchet reads any more, even when it was the last one, unless the branch turns it into a tombstone with `-Drop -Reason '<why>'`, which writes the reason into the file ([#5131](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5131)).

Closes the last loophole after #5125 and #5129. No repo has adopted a ratchet yet, so this only matters to someone who tries to stop holding a check without saying why.
**Score:** 1

#### What makes this deploy extra special

A consumer can still retire a check it no longer wants; the one thing it owes is a sentence in the diff.
**Score:** 1

#### Pull Request

Quality ratchet: a dropped check needs a recorded reason

Plugins: dkj-repo-workflow

[PR #5135](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5135)

---

### DEPLOY: fix/5129-ratchet-moved-baseline · 20261214-221856Z

Moving a quality ratchet's `Baseline` path in `Get-QualityRatchets` no longer gets a hand-raised ceiling past the gate. Where the trunk has no baseline at the new path, `check-quality-ratchet.ps1` finds the trunk's baselines by content and holds the ratchet against the trunk baseline that carries the same check name; a new baseline beside a trunk baseline whose check name no ratchet carries any more (a check moved and renamed) passes only with a new `-Raise -Reason` ([#5129](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5129)).

Closes the other half of the loophole #5125 began to close; no repo had adopted a ratchet yet, and it only matters to someone who tries to loosen a ceiling by moving its file.
**Score:** 1

#### What makes this deploy extra special

A consumer that adopts the ratchet can move its baseline file freely; only a loosening that comes with it needs a reason.
**Score:** 1

#### Pull Request

A moved ratchet baseline is compared with the trunk's old file

Plugins: dkj-repo-workflow

[PR #5132](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5132)

---

### DEPLOY: feat/5125-ratchet-raise-marker · 20261214-214035Z

A quality-ratchet baseline edited upward by hand in a pull request no longer passes the gate. The ratchet now holds each baseline against its version on the trunk, and a ceiling that rose there passes only when the baseline carries a new `"raised"` reason, which `check-quality-ratchet.ps1 -Raise -Reason '<why>'` writes. A checkout with no trunk to compare with says so in one `[NOTE]` line and judges the counts alone, and in CI that case fails, so a ratchet CI step needs `fetch-depth: 0` ([#5125](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5125)).

Closes a hole found in the security review of #5115 before any repo adopted a ratchet; nobody notices it unless they try to loosen a ceiling by hand.
**Score:** 1

#### What makes this deploy extra special

A consumer that adopts the ratchet gets a ceiling that can only go up with a reason in the diff; until then they see nothing.
**Score:** 1

#### Pull Request

Quality ratchet: a raised ceiling needs a recorded reason

Plugins: dkj-repo-workflow

[PR #5130](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5130)

---

### DEPLOY: feat/5121-trunk-merge-base-lib · 20261214-172254Z

The secret scan and the affected-suite selection now find the branch's merge-base with the trunk through one shared helper, `Resolve-TrunkMergeBase` in the new `scripts/lib/trunk-base-lib.ps1`, instead of two copies of the same rule that could drift apart. Behaviour is unchanged. The failure it prevents has not happened yet: a fix to one copy (a new trunk seam, a changed fallback) missing the other, so the secret scan would scan a different range than the suite selection measures.

**Score:** 1

#### What makes this deploy extra special

Nothing a consumer notices: the gates resolve the same base as before.

**Score:** N/A

#### Pull Request

One shared trunk merge-base helper for gate-lib and secret-scan-lib

Plugins: dkj-repo-workflow

[PR #5128](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5128)

---

### DEPLOY: feat/5115-quality-ratchet · 20261214-170936Z

A repo can now hold a counted check of its own product to a baseline that may only go down (#5115).
Declare it in the new optional `Get-QualityRatchets` in `scripts/repo-config.ps1`: a command that prints
one `<path><TAB><count>` line per file, and a committed baseline file. The lint gate then fails any file
whose count rises, while a file that falls passes and invites `check-quality-ratchet.ps1 -Record` to lock
the gain in. It runs after your lint script in `open-pr`, `-GatesOnly` and `cut-release`, and in
`live-preflight`. CI needs one step of your own beside the lint script. A repo that declares nothing pays
nothing, and `script-contract-sessioncheck` lists the seam as unanswered until you define it,
`return @()` included. The setup is on [`CONTRIBUTING-portable.md`](../../plugins/dkj-repo-workflow/CONTRIBUTING-portable.md).

**Score:** 3

#### What makes this deploy extra special

A store whose only product check is theme-check, pass or fail, can stop warnings from piling up under a
green gate: existing debt shrinks at its own pace, and new debt is refused at the PR that writes it.

**Score:** 3

#### Pull Request

Quality ratchet: a consumer's counted check held to a baseline that may only go down

Plugins: dkj-repo-workflow, dkj-specialists-shopify

[PR #5127](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5127)

---

### DEPLOY: feat/5116-gitleaks-secret-scan · 20261214-163121Z

The PR gate now scans the branch's own commits for secrets, with [gitleaks](https://github.com/gitleaks/gitleaks) pinned at 8.30.1 and accepted only when its release archive matches the SHA-256 written in `secret-scan-lib.ps1`. `open-pr` runs the scan between the lint gate and the suites, and in this repo a `secrets` CI job, run `-Strict`, is now part of the required `lint-en-tests` check. A finding blocks the push and is printed without the secret. A false positive is answered in the repo with a `.gitleaksignore` fingerprint, a `gitleaks:allow` comment or a `Get-SecretScanAllowlist` entry with its reason, and `-SkipSecretScan` is the escape valve, recorded in the PR body (#5116).

**Score:** 3

#### What makes this deploy extra special

Every consumer's `open-pr` now downloads gitleaks once per machine (from GitHub, about 8 MB) and scans the branch before pushing. A branch carrying something gitleaks reads as a secret is stopped until it is rotated, allowlisted or deliberately skipped. Offline, the scan warns and lets the push through. Consumers' own CI is not changed; adding a `-Strict` step there is up to each repo. See the [`open-pr` skill](../../plugins/dkj-repo-workflow/skills/open-pr/SKILL.md#the-secret-scan-a-pinned-gitleaks-over-the-branchs-own-commits).

**Score:** 4

#### Pull Request

a pinned gitleaks secret scan of the branch's own commits in the PR gate

Plugins: dkj-repo-workflow

[PR #5124](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5124)

---

### DEPLOY: fix/sweep-takes-all-issues · 20261214-162116Z

The sweep and its session check no longer steer a session to `-Author @me`. They say a sweep takes every
open issue whoever filed it, and that `-Author @me` only narrows it when somebody asks for that. The
filter itself is unchanged (#4337). The claim marker is what keeps two sweeps apart, not the author.

**Score:** 2

#### What makes this deploy extra special

In a tracker two people share, a sweep now picks up the other person's open issues too, rather than
skipping them as `not authored by` because the session check pointed it at `-Author @me`.

**Score:** 3

#### Pull Request

Sweep: steer to every open issue, -Author @me only as an opt-in narrowing

Plugins: dkj-repo-workflow

[PR #5123](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5123)

---

### DEPLOY: fix/5118-takeover-self-email · 20261214-160626Z

`claim-issue -TakeOver` now recognises your own commits by their email as well as their name. A branch you
committed to from another tool or machine, where git wrote a different display name under the same address,
used to refuse as somebody else's work and pointed you at `DKJ_OWN_ACCOUNTS`, which takes logins and could
not help (#5118). A commit under another address is still refused.

**Score:** 2

#### What makes this deploy extra special

A sweep can pick up your own unshipped branch from yesterday's session without a detour through settings.

**Score:** 2

#### Pull Request

claim-issue -TakeOver recognises a branch commit under this checkout's own email

Plugins: dkj-repo-workflow

[PR #5119](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5119)

---

### DEPLOY: fix/5108-inbound-bwj-back-link · 20261214-154636Z

`report-issue` now says what a store session owes when it files an inbound issue about this extension
on `DKJ-Solutions/dkj-marketplace` (#5108). That issue carries `bwj`, so it also takes the
`## Why bwj` section at the create, and step 3's `Asana:` line and `asana-task` marker once the card
exists. Each `gh` call goes to that repo. Before this, the store session made the card but left the issue
unlinked, and every next session in the source repo opened on an `[ERROR]` for a card that existed.

**Score:** 2

#### What makes this deploy extra special

N/A: it changes which writes a filing session makes, not what a user of the plugins sees.

**Score:** N/A

#### Pull Request

report-issue: a cross-repo filing on the source repo writes its back-link and Why bwj

Plugins: dkj-repo-workflow-bwj

[PR #5111](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5111)

---

### DEPLOY: fix/5104-sibling-sole-url-not-owner · 20261214-150725Z

A sibling issue that names the owner issue's Asana task only by its URL no longer speaks on that task.
When such an issue closes, reopens or gains its link, `asana-closed-message` first checks whether
another issue of the repo carries the task's `asana-task` marker. If one does, it posts nothing, moves
no card and sets no `result-owed`, so the requester no longer gets a promised result message after the
real one, and the session no longer opens on a false result-owed `[ERROR]` (#5104). If that check
cannot be read, the workflow posts as before. A store takes the fix by moving its scripts pin to this
release.

**Score:** 2

#### What makes this deploy extra special

The requester on a split ticket hears the result once, from the issue that owns their task.

**Score:** 2

#### Pull Request

asana-closed-message: a sibling issue citing the owner's task URL is not the task's owner

Plugins: dkj-repo-workflow-bwj

[PR #5114](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5114)

---

### DEPLOY: fix/consumers-git-content-allowlist · 20261214-144432Z

`git-content-sessioncheck` stops asking to move `consumers/` out of git. The folder is the consumer
registry, not data a user keeps: `check-consumers.ps1`, `check-consumer-siblings.ps1`, the consumer
dashboard and `repo-session` act on it, and `consumers.tests.ps1` reads it in CI, so moving it out would
break those gates. It is now named in `Get-GitContentAllowlist` with that reason.

**Score:** 1

#### What makes this deploy extra special

N/A: a session-start notice in this repo only; nothing a consumer installs changes.

**Score:** N/A

#### Pull Request

Keep consumers/ in git: name it in the git-content allowlist

[PR #5110](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5110)

---

### DEPLOY: fix/5107-live-direct-write-kind-label · 20261214-142749Z

The issue a store's scheduled `live-direct-writes` check opens now carries `bug` beside
`live-direct-write` wherever the repo has a `bug` label, so a store that also runs `dkj-repo-workflow-bwj`
no longer opens its next session on a missing-kind-label `[ERROR]` for it and nobody labels it by hand.
A repo without a `bug` label gets its report exactly as before. Measured in one store, where a report
opened on December 11 was reported three days later and labelled by hand.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix itself: one label added at creation, no new behaviour to announce.

**Score:** N/A

#### Pull Request

live-direct-writes opens its issue with a kind label

Plugins: dkj-specialists-shopify

[PR #5109](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5109)

---

### DEPLOY: feat/5093-asana-link-on-open · 20261214-141343Z

An issue filed with the `asana-task` marker by a route other than `report-issue`, such as a plain
`gh issue create`, now gets the task-side link writes from the `asana-closed-message` workflow (#5093).
On `opened`, or on an edit that adds the marker to an open issue, the workflow writes the
`Tracked on GitHub:` line on top of the task, moves the card forward into Filed on the repo's own board,
and posts the fixed `created:` comment. It skips each write that is already there, so the normal
`report-issue` route writes nothing twice. A store takes it by re-placing the workflow from the
template and moving its scripts pin to this release. Until then, `closed-message-sessioncheck` reports
the copy as differing.

**Score:** 3

#### What makes this deploy extra special

A colleague whose Asana request becomes a GitHub issue hears that the work has started, whichever way
the issue was filed. Before this, the first thing they read could be that the work was finished.

**Score:** 3

#### Pull Request

asana-closed-message makes the task-side link writes for a marker on an open issue

Plugins: dkj-repo-workflow-bwj

[PR #5105](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5105)

---

### DEPLOY: docs/5101-asana-ticket-two-subjects · 20261214-135837Z

`report-issue` and `asana-intake` now say what to do with an Asana ticket that carries several
subjects: one issue owns the ticket, holding the subjects as a checklist or as siblings filed without
the task marker. Before this, a session followed *one subject per issue*, linked two issues to one
task, and found the clash only at the go-live block (#5101).

**Score:** 2

#### What makes this deploy extra special

A BWJ developer taking in a colleague's ticket with two requests now files it right the first time,
instead of unlinking an issue and merging branches at the go-live step.

**Score:** 2

#### Pull Request

asana-intake and report-issue: one issue owns an Asana ticket with several subjects

Plugins: dkj-repo-workflow-bwj

[PR #5103](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5103)

---

### DEPLOY: fix/5100-update-plugins-35b-diagnostics · 20261214-133246Z

When an output assert in `update-plugins.tests.ps1` fails, the suite now prints what the run printed
instead, once per run. Case 35b went red once on CI with exit 1 and neither of its expected lines, and
the log could not say which line came in their place (#5100). That dump then showed the cause: an
unmeasured plugin-update capture (#1931) makes step 2b skip, so the pin scenarios now re-run once when
that happens.

**Score:** 1

#### What makes this deploy extra special

N/A: a test-suite diagnostic that does not reach a plugin user.

**Score:** N/A

#### Pull Request

update-plugins.tests: pin scenarios survive an unmeasured capture, and output asserts print the run on failure

[PR #5102](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5102)

---

### DEPLOY: feat/5094-sessionstart-owner-lines · 20261214-130837Z

The SessionStart lines you see are shorter and lead with what to do (#5094). When every dkj plugin
loads the same project/user version pair, the update line names that pair once with a count instead of
once per plugin, and starts with `Run /dkj-repo-workflow:update-plugins, then restart the session:`;
the out-of-date line starts with that action too. A session-check error summary now names the errors
(up to three, then `+K more`) instead of only counting them and asking you to ask Claude. The Admin
line keeps to its URL: the `.vscode/settings.json` routing advice goes to Claude's context only.

**Score:** 2

#### What makes this deploy extra special

At session start the owner can read which check failed and what to run, without asking.

**Score:** 2

#### Pull Request

SessionStart owner lines: collapse a uniform version pair, name the errors, keep the Admin line to its URL

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #5097](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5097)

---

### DEPLOY: fix/5095-update-plugins-stale-record · 20261214-115809Z

`update-plugins` no longer reports a checkout as current when the CLI's update left its record behind
(#5095). After the update calls it compares the version this checkout actually runs with the
marketplace clone's. An older copy gets a red `[STUCK]` line with the reinstall commands, and the run
fails instead of counting it as "already at the latest version". In a bwj store, step 2b now moves
the Asana workflows' scripts pin to the clone's release, never to the version of whichever copy of
`move-scripts-pin` resolved, and it refuses to run a copy that disagrees with the clone. A pin left
behind under a green line, which kept the fixes of #5058 and #5066 out of a store, is now reported.

**Score:** 3

#### What makes this deploy extra special

A checkout that `update-plugins` cannot actually move is named, together with the commands that move
it, instead of being reported as current.

**Score:** 3

#### Pull Request

update-plugins: a record the CLI's update leaves behind the clone is reported, and step 2b pins to the clone's release

Plugins: dkj-repo-workflow

[PR #5099](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5099)

---

### DEPLOY: fix/5096-dev-preview-fixture-admin-assert · 20261214-105853Z

`dev-preview-sessionstart.tests.ps1` runs to its end again (#5096). Its fixture had stopped creating the
folder it writes the session-start snapshot into, so the suite ended partway, and the asserts after that
point never ran. Repairing the fixture showed one of them was stale: it looked for Admin's product link as a
`menu-item` card, a form Admin's home page has not used since #3830. It now asserts the table row the page
actually draws. Admin itself did not change.

Tier 1, because it prevents a failure that has not yet reached anyone: a regression in Admin's home page
or the session-start snapshot cards would have passed unseen, because the asserts that guard them were
not running.

**Score:** 1

#### What makes this deploy extra special

A test-only change inside this repo; nothing a consumer runs changes.

**Score:** N/A

#### Pull Request

dev-preview-sessionstart: repair the fixture crash and the Admin assert it hid

[PR #5098](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5098)

---

### DEPLOY: fix/asana-scripts-pin-8-14-0 · 20261214-100659Z

The Asana workflows check the shared scripts out at v8.14.0, the release this repo's plugins run, so
the messages they post on an Asana task use that release's wording.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Asana workflows: shared scripts pin moved to v8.14.0

[PR #5092](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5092)

---

