# dkj-repo-workflow-bwj -- BWJ's shared extra layer, packaged so two repos cannot drift on it

**This is the shared law layer for BWJ's two Shopify stores -- `smartwatchbanden` and
`xoxowildhearts`.** The two repos are named by **store, not by org**, deliberately: they sat side by
side in `BWJ-ecommerce` until September 7, 2026, when `smartwatchbanden` moved to `BWJ-Development` as
a fresh repo and the old one was archived. There is no redirect behind the old name, and the move may
not be finished -- so an org in a scope statement is a fact with a shelf life, while the store names
are what this plugin is actually about. The two repos are identical in behaviour and differ only in brand,
and the consumer register already flags them as the pair most at risk of quietly diverging. This
plugin is the thing that holds them together on the points that belong to exactly these two repos
and to none of the others Dave runs.

**And one of the four chapters below now reaches two more repos -- the other three do not.**
`dkj-marketplace`, this plugin's own source repo, was admitted to ticket handling alone on
September 14, 2026 (commit `b9b2a65a`): it is the one chapter whose subject -- a discovered issue --
exists here too, where the other three are Shopify-store policy and this repo runs no store.
`phone-factory`, BWJ's Lightspeed store, was admitted the same way on October 2, 2026 (#2705): the
other three chapters are written against the Shopify theme and CLI, which it does not run. Each
chapter page states its own reach and, where it widened, cites that decision; this overview does not
repeat the detail.

**It has four chapters, and each has its own page:**

| chapter | the page | what it answers |
|---|---|---|
| **ticket handling** | [`WORKFLOW-portable.md`](WORKFLOW-portable.md) | what happens between spotting a problem and it being tracked where every BWJ colleague can see it |
| **the sync log** | [`SYNC-LOG-portable.md`](SYNC-LOG-portable.md) | what a `sync/` branch owes -- a durable record of what a third party did on the live theme, in the tree rather than only in a merged PR body |
| **the preview handover** | [`PREVIEW-portable.md`](PREVIEW-portable.md) | what a preview handover owes and how it reaches the reviewer -- the control variant beside the preview, on one link to a published page rather than a table of URLs |
| **the theme lifecycle** | [`THEME-LIFECYCLE-portable.md`](THEME-LIFECYCLE-portable.md) | what the estate owes at the two moments it grows -- a verified backup of live rotated at the release cut, and a sweep of this repo's spent previews after the live push |

They are separate chapters rather than sections of one page because they answer different
questions for different readers, and each of the last three was added later -- the sync log on inbound
[#1382](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1382), the preview handover on inbound
[#1874](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1874), the theme lifecycle on inbound
[#1965](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1965). Shipping several portable
pages is the established form here -- `dkj-repo-workflow` carries three.

**The chapters are policy, never mechanism.** The sync machinery lives
elsewhere (`dkj-specialists-shopify`); what this plugin states is what
the two repos *owe*, which is Dave's house rule for them rather than a fact about Asana or Shopify.

**Beside the chapters, it now also ships mechanism the two stores share** -- see
[What this plugin owns](#what-this-plugin-owns) below. That is a deliberate widening
of the line above rather than a contradiction of it: a chapter is policy, and what sits in
[`scripts/`](scripts/) is the code both repos were writing twice.

## It is an add-on, not a replacement

`dkj-repo-workflow-bwj` **layers on top of `dkj-repo-workflow`** -- it does not stand in for it. It
extends exactly four seams of that workflow: *ticket-work, the layer before the branch*, *what a
`sync/` branch owes*, which that workflow deliberately exempts and leaves to the repo, *what a
preview handover contains* once the consumer's own rule says one is owed, and *what the theme estate
owes at a push and a cut*. It says
**nothing** about how a branch is named, which changes owe a preview, what a change owes before it can
open a PR, or what a release is -- those are still `dkj-repo-workflow`'s answers, unchanged. So the two do not hand
the specialists two contradicting answers to the same question; they answer different questions.

**One clause of that sentence was overtaken on September 18, 2026 and is corrected rather than
deleted.** *"Which changes owe a preview"* is no longer something this plugin says nothing about: it
now states that the **question** is asked on every branch, as the last step under `### CREATE` (see
below). What it still enumerates nowhere is which changes count as visible -- that judgement, and the
consumer's own reach rule, are untouched.

That is the deliberate reading of the "second workflow" note left in
[the `dkj-specialists` README](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-specialists/README.md#teams-and-workflows--whats-the-difference) after
[#886](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/886): a second workflow plugin is
safe here **because it is additive and non-overlapping**, not because the old guard was wrong.

**It carries no specialists.** A workflow changes how the existing ones work, not who they are.
Enabling this without `dkj-specialists-alpha` gives you a skill with nobody to invoke it; it also expects
`dkj-repo-workflow` to be enabled, because its rule begins where that workflow's ticket-work
step begins.

## What the cycle gains here

**Install this beside `dkj-repo-workflow` and that workflow's cycle gains exactly two steps.** Everything
before the step list is unchanged -- the issue, the branch, its `.dkj/dkj-repo-workflow/<branch>.md`, the writing of
`### PLAN` / `### CREATE` / `### TEST` -- and nothing already in that document is rewritten
(Dave, September 18, 2026,
[#2100](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2100)).

| the step | where it sits in the cycle | the rule |
|---|---|---|
| **Is the change visible in the frontend / storefront?** | the **last** step under `### CREATE`, written by `new-branch` from the store repo's `Get-BranchClosingSteps` seam | a `- [~]` with its reason where nothing renders; otherwise a preview theme, a comment on the GitHub issue carrying the steps and the URLs, and `- [x]` only once a **person** confirms they looked -- [`PREVIEW-portable.md`](PREVIEW-portable.md) |
| **The go-live half of the paste-ready block** | just before the GitHub issue is closed | the block gains the next release date (none in a repo that declares no store, #5472) and the live URLs per market (a version only where `-Version` names one), written by `build-golive-block.ps1` -- [`WORKFLOW-portable.md`](WORKFLOW-portable.md) |

**They are not a fifth chapter, deliberately.** Each belongs to the subject a chapter already owns --
previews, and ticket handling -- so it is written there, and this table is an index rather than a
third copy. What the index buys is the one question neither chapter answers on its own: *what does my
cycle gain by installing this?*

**Their reach is each chapter's own reach, not a new one.** The storefront step is chapter three's, so
it applies in the two store repos and nowhere else -- a repo with no theme has nothing to preview. The
go-live block is chapter one's, so it reaches the source repo too; there the live-URL list is simply
empty, because that repo declares no markets.

## Chapter one -- ticket handling, in one paragraph

A discovered issue is **created on GitHub first** -- GitHub is the source of truth, full technical
detail, the normal `dkj-specialists-alpha` filing bar unchanged. It is **classified in the same breath**: always a `bug`
or a `feature` label, plus the reach label where management and the commissioner would notice
it, both set at creation so nobody has to classify a tracker by hand a second time. It is then
**mirrored to Asana** as a colleague-friendly variant: plain language, outcome-framed, no code or
repo jargon, so any BWJ colleague can read it. The two are **cross-linked both ways**, and the task
lands in the board's `Filed` section.

**Messages connect the two afterwards: the closed message and the reopened message** (Dave, October
5 and 6, 2026, #2818 and #2854). Closing the GitHub issue as completed makes the `asana-closed-message`
workflow, which `adopt-dkj-repo-workflow-bwj` copies into each store, post one comment on the task: the closed
line and the go-live block the shipping session left on the issue -- unless that block is from before the issue's last reopen, when the comment says this round's result follows (#2968). Reopening it posts the reopened line,
so the requester stops testing. Closing it as not planned with an `awaiting-*` label kept on posts the
on-hold line (#2902, #3494), so a parked ticket never reads as finished; closing it as not planned with no label posts the withdrawn line (#5080), so the card no longer says in progress. The `Prio-Score` to prio-label sync came back too (Dave, October 12, 2026,
[#2945](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2945)), as the separate `asana-prio-label`
workflow adopt copies beside it, and in `smartwatchbanden` the `asana-open-section` sweep keeps an open issue's card out of the sections before `Filed` (#4056). The rest of the asana-mirror CI automation is **retired**: the moving of
the card through the board's numbered sections, the daily reconciliation sweep and the backstop comment. Two moves came back: a completed close that carries a block moves the card into `InReview` (#3248), and a reopen moves it into `InDevelopment` and marks a completed task incomplete (#3562), each after its message. Every other move is a person's. Also still running is the gate on the create-task call, `hooks/guard-asana-mirror.ps1`, which
was never part of that CI. Its pickup-side counterpart, `hooks/asana-link-pickupcheck.ps1`, warns the
session after `claim-issue` or `new-branch` picks up an issue that names Asana but links no task (#2919),
asks about one that neither links nor mentions Asana, and names a task linked from two open issues (#2928).
**The task is still never ticked off by this plugin** (Dave, September 1, 2026): only the colleague who
asked for it can say it is *good*.

**And a ticket that arrives the other way -- filed in Asana as a request -- has one form in both
stores**: the Asana assignee decides whose ticket it is, and a seven-row header, a closed `State`
vocabulary and a fixed route of sections carry it from *what we know* to *completed*. That is BWJ's
answer to `dkj-repo-workflow`'s *What your repo answers* list, and it lived in `smartwatchbanden` alone until
inbound [#2353](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2353) moved it here.

The whole rule, with the field-by-field shape of the Asana variant, the cross-link markers and that
ticket form (step 8), is in [`WORKFLOW-portable.md`](WORKFLOW-portable.md) -- that is the page to read,
and the page to point BWJ colleagues at.

## Chapter two -- the sync log, in one paragraph

A `sync/` branch mirrors what a **third party** changed on the live Shopify theme. It is deliberately
exempt from the changelog -- that is somebody else's change, not this repo's -- which until inbound
[#1382](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1382) left it the only branch in
the workflow owing **nothing durable at all**: the sole account of what was taken and what was held
back was the PR body on GitHub, in two repos whose standing rule is that a sync PR does *not* wait
for review. So a sync now owes a **sync-log entry** where an ordinary branch owes a changelog entry:
`.dkj/dkj-repo-workflow-bwj/SYNC-LOG.md`, beside `.dkj/dkj-repo-workflow/`, newest at the top, one entry per sync branch, written
and committed by `sync-main.ps1` in the same breath as the branch itself. It is never folded, never
cut, and never reaches a release note.

The mechanism is `dkj-specialists-shopify`'s and reaches every Shopify consumer; the **policy** is this
plugin's, and it is silent until a repo answers one seam -- `Get-ShopifySyncLogPath`. The whole rule,
the entry's shape, and why there is no gate are in
[`SYNC-LOG-portable.md`](SYNC-LOG-portable.md).

## Chapter three -- the preview handover, in one paragraph

Where a change owes a preview, the handover is a **pair per market**: the preview URL, and the
**control** -- the same page on the live theme, so the reader sees the difference instead of recalling
it. A preview alone shows what a page will look like, never what changed, and the half it leaves out is
exactly the judgement it was pushed for. It costs nothing to add: the changed page has already been
resolved per market to build the preview list. The one thing that has to be written down is **what the
control URL is** -- it names the **live theme id** (`Get-ShopifyLiveThemeId`, which the repo already
answers for the live-theme guard), and not the bare URL with the parameter dropped. `preview_theme_id`
sets a cookie, so after a preview has been opened the bare URL keeps serving the preview theme: the
control tab silently agrees with the preview, and the reviewer concludes nothing changed. Measured, with
the two neighbouring wrong answers, in [`PREVIEW-portable.md`](PREVIEW-portable.md).

**And pinning that control settles the THEME, not the feature's own STATE.** Preview and live share an
origin, so they share `localStorage`, `sessionStorage`, IndexedDB and a feature's own cookie -- and a
reviewer who has used the feature before carries a stored value into both tabs, which agree again for a
second reason the pinned control does not touch. So where what the reviewer must see depends on
persisted client state, the handover owes a **reset step** -- a private window -- named in the same
block as the device and the viewport. Measured too, in the same page.

**And the pair is handed over as ONE LINK to a published page, never as a table of URLs** (inbound
[#1873](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1873), the same day and the same
handover as the rule above). Pairing the URLs doubles them, and five markets by two variants is ten
URLs of 70 to 100 characters -- which a terminal wraps until the columns saying *which market, preview
or control* are gone, which cannot even be selected to copy, and which a phone cannot scan at all,
though a phone is where storefront work is judged. So the page carries one card per market: a QR code
to the preview, the pair as text beneath it, and above and below them what a URL cannot say -- how to
see the change, what the gates already proved, and the one question being asked. The rule is carried at
the print site too, generically, so it does not lose to `push-preview`'s own printed list. The page is
also where this chapter states what it deliberately does **not** decide: which changes owe a preview at
all, and when the PR may open, both still the consumer's and `dkj-repo-workflow`'s.

## What is in this folder

| what | what it holds |
|---|---|
| [`WORKFLOW-portable.md`](WORKFLOW-portable.md) | chapter one in prose -- ticket handling, read alongside your repo's own Asana config, including the form a ticket from Asana takes |
| [`SYNC-LOG-portable.md`](SYNC-LOG-portable.md) | chapter two in prose -- what a `sync/` branch owes, where the record lands, and what it stays out of |
| [`PREVIEW-portable.md`](PREVIEW-portable.md) | chapter three in prose -- what a preview handover contains, why the control URL names the live theme id and what that still does not settle, when the handover owes a client-state reset, and why the whole pair travels as one link rather than a table |
| [`THEME-LIFECYCLE-portable.md`](THEME-LIFECYCLE-portable.md) | chapter four in prose -- the push-then-cut order and what it makes the backup MEAN, the three standing approvals for deleting a theme and their bounds, and why the delete set is a prefix this repo wrote |
| [`scripts/`](scripts/) | the mechanism both stores share, to **dot-source** from the plugin cache rather than copy -- see [What this plugin owns](#what-this-plugin-owns) |
| [`templates/`](templates/) | the CI workflows a store **copies** rather than dot-sources, because GitHub runs a workflow only from the repo's own `.github/`. Only the workflow is copied: its script sits in `scripts/ci/` and the workflow fetches it from a SHA-pinned checkout of this repo ([#4351](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4351)). `asana-closed-message.yml` and its script, the closed, on-hold and reopened messages on the Asana task, and, for an open issue that gains its `asana-task` marker, the link line, the `Filed` placement and the `created:` comment where they are not already there ([#5093](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5093)) ([#2818](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2818), [#2854](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2854)), and `asana-prio-label.yml` and its script, the task's `Prio-Score` as a `prio-N` label ([#2945](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2945)), and `asana-open-section.yml` and its script, the daily sweep that moves an open issue's card from before `Filed` into `Filed` ([#4056](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4056)) |
| [`worker/`](worker/) | the one Cloudflare Worker both stores publish through, as source -- deployed once, never copied into a repo, and carrying no page content of its own |
| [`skills/`](skills/) | the skills a specialist invokes |
| [`hooks/`](hooks/) | eleven hooks. The PostToolUse hook `filed-with-stamp.ps1`: after a `gh issue create` on a store repo, it appends the plugin versions the session ran to the new issue's body as a hidden `<!-- filed-with: dkj-repo-workflow <v>, dkj-repo-workflow-bwj <v> -->` comment, so a malformed issue can be traced to whether its guard was installed; it fails open, and an inbound issue on the source repo is not stamped ([#4220](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4220)). The PreToolUse hook `guard-kind-label.ps1`: it refuses a `gh issue create` on a store repo whose labels hold none, or more than one, of `bug`, `feature` and `research`. Labels it cannot read, or a repo it cannot name, pass with a warning; an inbound issue on the source repo, and any repo that is not a store, is not judged at all ([#4197](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4197)). The PreToolUse hook `guard-subject-label.ps1`: it refuses a `gh issue create` on the source repo whose title names `dkj-repo-workflow-bwj` while its labels lack `bwj`, and warns where only the body names it, so an issue concerning BWJ is filed through `report-issue` and its card is not born late; labels or a title it cannot read pass with a warning ([#5068](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5068)). The PreToolUse hook `guard-asana-origin.ps1`: it refuses a `gh issue create` on a store repo whose body names a requester or quotes a task (English or Dutch) but links no Asana task, so a colleague's request passed on in chat is filed as the issue for that task, with the board searched first; the line `<!-- no-asana-task -->` states that the search found none, a body it cannot read passes with a warning, and the source repo is not judged ([#4477](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4477)). The PreToolUse hook `guard-reach-reason.ps1`: it refuses a `gh issue create` or `gh issue edit` that adds the reach label on an admitted repo while the body the call leaves has no `## Why <reach label>` section saying who notices the defect, and lets a body it cannot read through with a warning ([#4057](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4057)). The PreToolUse hook `guard-issue-reopen.ps1`: it asks the person in the session before `gh issue reopen` reopens an issue that links one Asana task, because the reopen posts a message on that task and is right only when repo code will change; every other reopen passes, and an issue it cannot read is asked about too ([#3076](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3076)). The PreToolUse hook `guard-stale-paste-block.ps1`: it refuses `ship-pr.ps1` and `open-pr.ps1` while an issue the PR will close carries a go-live block from before its last reopen, because the closed message would send the earlier round's result to the Asana task ([#2968](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2968)); `-GatesOnly` is skipped, it is an accident guard that fails open where it cannot read an issue, telling the session what it did not check, and asking a person first where the unchecked command is a close ([#3058](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3058)), and it judges every comment's block, trusted or not, so its pass is not proof; the closed-message workflow holds such a block back as well, for a merge the hook never saw. The same hook refuses `gh issue close` as completed on an issue that links one Asana task while it carries no block for this round, because a close by hand passes no ship ([#3004](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3004)). It also refuses a ship that would close an open issue carrying the board's label (`Get-RepoMirrorLabel`: the repo's fixed label, else the `Get-AsanaMirrorLabel` seam) while it links no Asana task, and in the source repo a diff touching this extension counts as that label, because `bwj-label-backstop` adds it only after the PR opens; the card comes first, then a `-NoResolves` ship ([#5176](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5176)). The PreToolUse hook `guard-asana-mirror.ps1`: it refuses an Asana create-task call for a task that cites a GitHub issue without the reach label, which is the one chapter-one rule a session was measured forgetting ([#2482](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2482)). Its pickup-side counterpart, the PostToolUse hook `asana-link-pickupcheck.ps1`: after `claim-issue` or `new-branch` picks up an issue, it warns when the issue names Asana but links no task, asks about one that neither links nor mentions Asana, names a task linked from two open issues, and names a linked issue without the reach label; it only adds context and never refuses ([#2919](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2919), [#2928](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2928), [#2940](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2940)). The hook `asana-subtask-context.ps1`, on two events: after an Asana `get_tasks` it adds the context that the listing carries no subtasks, so a task used as scope or about to be completed is read with `get_task` first, and before an `update_tasks` that completes a task it asks whether every subtask is complete; it only adds context and never refuses ([#5172](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5172)). The SessionStart check `closed-message-sessioncheck.ps1`: in the two stores it reports, one finding per workflow, an `asana-closed-message` or `asana-prio-label` copy that is missing or differs from the template, and a missing `ASANA_PAT` (the line names the workflows that repo copies); in `phone-factory` the same for `asana-closed-message` alone ([#3518](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3518)), because a copy is the one delivery a plugin update cannot make ([#2871](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2871), [#2945](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2945)); and a `scripts/repo-config.ps1` that states no `Get-ResolvesExemptMatchers`, because without it a merge closes an Asana-linked issue before its go-live block is on it ([#2959](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2959)); and an Asana-linked issue still open up to 14 days after the `-NoResolves` PR named for it merged, because an issue closes when its PR lands ([#3945](https://github.com/DKJ-Solutions/dkj-marketplace/issues/3945)); and an open issue, or one closed in the last 14 days ([#4726](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4726)), carrying the reach label that links no Asana task, the label -> card direction `guard-asana-mirror` does not hold ([#4053](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4053)); and an open issue carrying the reach label whose body has no `## Why <reach label>` section, which is what slips past `guard-reach-reason`'s fail-open cases ([#4230](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4230)); and, in every repo `guard-kind-label` judges, an open issue carrying none or more than one of the three kinds, which is what slips past that guard's fail-open cases ([#4219](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4219)) |

**No `subagents/`, no `manuals/`, no `blueprint/`.** Agents and manuals belong to a team. A workflow
carries hooks and a blueprint "only where it needs them". This one needed a hook once a prose rule was
measured failing, and a second once a copied workflow was measured missing. It still needs no blueprint.

## What this plugin owns

**Anything the two stores share goes to `dkj-repo-workflow-bwj`, unless it is obviously universal**
(Dave, September 11, 2026, on
[#1881](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1881)). That is the whole ruling, and
it decides where a mechanism lives the moment a second store turns out to need it.

**What it is answering.** The sibling check
([#1869](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1869)) compared the two stores for
the first time and found 69 mechanisms only one of them has, 19 shared files that have grown apart, and
5 pairs that are one capability under two filenames. The load-bearing instance is
`prune-merged.ps1`: asked for centrally through the inbound route, shipped in `dkj-repo-workflow` 4.21.0,
adopted by one store and still hand-carried in the other three weeks later. **The inbound route worked
and nothing propagated the result to the second consumer.** Making that a rule needed one decision --
*which plugin* -- and the answer above is it.

**Why here and not in `dkj-repo-workflow`.** `dkj-repo-workflow` is enabled by every consumer of this marketplace,
and a mechanism that reaches all of them for the benefit of two stores is the larger blast radius. The
price is accepted and stated: `dkj-repo-workflow` stays thinner than it could be, and the two stores get a
BWJ-only copy of things that are arguably universal -- a test harness is the standing example. *Obviously
universal* is the exception rather than the default, and it means the mechanism has a demonstrated
reader outside these two repos, not that one can be imagined.

**Two homes this ruling does not touch:**

- **`dkj-specialists-shopify`** already owns the theme mechanisms -- `push-preview.ps1`, `sync-main.ps1`,
  `preview-theme.ps1`, `sync-rules.ps1`. A store still carrying its own copy of one of those is an
  **adoption gap**, not an ownership question; the answer is to forward to the plugin, not to move
  anything.
- **Your own `scripts/repo-config.ps1`** keeps the *data*. Only the mechanism travels: the domain
  table, the theme ids, the board gid and the workspace stay a seam answer in each store, which is what
  lets one mechanism serve two brands.

### The second question, before you build anything

A store repo's own rule asks **"does the plugin provide this?"** -- and that is a one-repo question. With
a structural N of two it answers *"no duplication"* right up until somebody opens the other repo, which
is exactly how the divergence above accumulated. So it is joined by a second:

> **"Is there a second store that needs this too?"**

If the answer is yes, it belongs here, and the branch that builds it files the inbound issue that brings
it here rather than landing a second local copy. The sibling check is the backstop, not the rule: it
reports after the fact and refuses nothing.

### What ships under it today

| what | where | notes |
|---|---|---|
| the test harness | [`scripts/tests/test-lib.ps1`](scripts/tests/test-lib.ps1) | the assert helpers, `ConvertTo-CapturedText`, `Add-SuiteFault` and `Assert-PluginLoadedForProject` -- the superset of what the two stores each had, in English |
| the market URL builder | [`scripts/lib/market-urls.ps1`](scripts/lib/market-urls.ps1) | the storefront and preview URLs per market -- the superset of what the two stores each had, in English. The market table itself stays a `Get-StorefrontMarkets` seam answer per store |
| the documentation linter and its Stop hook | [`scripts/maintenance/lint-brain.ps1`](scripts/maintenance/lint-brain.ps1) + [`scripts/maintenance/lint-changed-hook.ps1`](scripts/maintenance/lint-changed-hook.ps1) | the union of the two stores' diverged copies, in English: dead links and anchors, mojibake, the `-ExecutionPolicy` flag, stale version claims, a paragraph pulled into a blockquote, plus the opt-in `tests/` table and README index checks. It lints the repo it is run in; what differs per repo is read from that repo's `scripts/repo-config.ps1` (`Get-LintBrainOptions` and the workflow's record-root seams). The hook counts every error category from one run and is not yet registered in `hooks/hooks.json`, because the stores still register their own copy |
| the theme-reference check | [`scripts/task/check-theme-refs.ps1`](scripts/task/check-theme-refs.ps1) + [`scripts/lib/theme-refs-rules.ps1`](scripts/lib/theme-refs-rules.ps1) | whether a theme's templates and section groups call sections that exist, and which sections nothing calls -- the reconciliation of the two stores' diverged copies, in English (#4272). The optional seam `Get-ThemeRefsAllowedMissing` carries a store's accepted findings, each with its reason |
| the theme-check gate shape | [`scripts/task/check-theme-gate.ps1`](scripts/task/check-theme-gate.ps1) + [`scripts/lib/theme-check-gate-rules.ps1`](scripts/lib/theme-check-gate-rules.ps1) | that the required CI check enforces theme check's outcome and that `.theme-check.yml` names only checks measured to exist; runs no theme check. The optional seam `Get-ThemeCheckExtraChecks` adds a store's own measured check names (#4272) |
| the shared pages worker | [`worker/bwj-pages-worker.js`](worker/bwj-pages-worker.js) + [`scripts/task/publish-page.ps1`](scripts/task/publish-page.ps1) + [`scripts/lib/page-publish-rules.ps1`](scripts/lib/page-publish-rules.ps1) | **one** Cloudflare Worker for both stores, serving a built page at an unguessable path -- see [The shared pages worker](#the-shared-pages-worker) below |
| the preview handover builder | [`scripts/task/build-handover-page.ps1`](scripts/task/build-handover-page.ps1) | builds the preview handover as an Admin page, `/dev/handover/<name>`: a card per market with a QR code to the preview and the live-pinned control, and the other three blocks [`PREVIEW-portable.md`](PREVIEW-portable.md#the-shape-of-the-handover) names; prints the one link (#3925) |
| the backlog page builder | [`scripts/task/build-backlog-page.ps1`](scripts/task/build-backlog-page.ps1) + [`scripts/lib/backlog-page-rules.ps1`](scripts/lib/backlog-page-rules.ps1) | writes `minor-backlog.html` from the open, reach-labelled issues, showing each one's mirrored Asana task text -- see [`build-backlog-page`](skills/build-backlog-page/SKILL.md) |

#### The shared pages worker

**Issue [#1977](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1977): both stores publish
through ONE worker.** It carries the pages a colleague outside the development work has to read --
the release notes, and the minor backlog
[`build-backlog-page`](skills/build-backlog-page/SKILL.md) builds (issue
[#1979](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1979)) -- because those documents
live as markdown, or as issues and Asana tasks, in a **private** repository, which is the right home
for them and the wrong place to read them.

**`dkj-repo-workflow`'s own worker could not be that one, and the reason is mechanical.**
`build-release-notes-page.ps1 -Worker` writes the page into `worker.js` **as a literal**, and
`wrangler deploy` replaces the whole script -- so pointing both stores at one worker name means
whichever deploys last erases the other store's page. Silently: both runs report success, and the
loss is found by whoever opens a link that used to work.

**So this worker carries no content at all.** The pages sit in Cloudflare KV, one key per
`<kind>:<token>`, and a redeploy from either store re-uploads byte-identical code. That is what makes
*the same worker* a true statement rather than a race, and it is the property
`scripts/tests/bwj-page-publish.tests.ps1` in the source repo exists to keep -- including the seam
between two languages, where the list of kinds is written in a `.ps1` and in a `.js` and nothing else
can hold the two together.

**What differs per store is the path token and nothing else.** Both repos answer the same four seam
values -- one account, one namespace, one worker, one origin -- so the token is the only thing that
makes one store's URL not the other's, and it is why two stores can share a namespace without being
able to reach each other's pages by accident. The whole procedure, the token doctrine and what the
path does and does not lock are in [`publish-page`](skills/publish-page/SKILL.md).

**Adopting the test harness** in a store repo: replace the local `scripts/tests/test-lib.ps1` with a
forwarder that dot-sources this one out of the plugin cache, resolved through that repo's
`scripts/lib/plugin-scripts.ps1` -- the shape `prune-merged.ps1` already uses there. Keep the file name,
because every suite already dot-sources `test-lib.ps1` from its own folder: the forwarder costs one file
and no suite changes.

**Adopting the documentation linter needs no forwarder** (#4314). The lint gate (`open-pr`, `ship-pr`,
`cut-release`, `live-preflight`) uses a **rooted** `Get-LintScript` as it is, and starts the plugin's
script in the repo root, which is the tree `lint-brain.ps1` lints when it is given no `-Path`. So the
store answers the seam in `scripts/repo-config.ps1` with the plugin's own path and deletes its
`scripts/maintenance/lint-brain.ps1`:

```powershell
function Get-LintScript {
    . (Join-Path $PSScriptRoot 'lib\plugin-scripts.ps1')
    Resolve-PluginScript -Plugin 'dkj-repo-workflow-bwj' -RelativePath 'scripts\maintenance\lint-brain.ps1'
}
```

A repo-relative answer still resolves against the repo root, exactly as before.

**Adopting the market URL builder** is the same forwarder shape, and it keeps whichever file name that
store's callers already use -- `market-domains.ps1` in one repo, `market-urls.ps1` in the other. Two
things beside the forwarder are real work rather than a rename, and both are named in the lib's own
header: `Get-StorefrontMarkets` has to be answered in `scripts/repo-config.ps1` first, and
`Get-PreviewPrimeUrl` (singular) is replaced by `Get-PreviewPrimeUrls` (plural), which a caller has to
loop over. That plural is the one place where converging two stores **changed** an answer rather than
merging one: a preview cookie is set per domain, so a single prime URL is right for a one-domain store
and silently primes one of five for the other -- inside the very check that exists to prove the reader
is not looking at live.

**Why the market table is the one thing that did not travel.** It is the *data*, and the split between
mechanism here and data in each store's seam is what lets one builder serve two brands that share no
domain at all. One store runs its markets on five separate domains; the other runs them on a single
domain with locale path prefixes. Copying either table onto the other store produces URLs that do not
exist -- which is also why neither repo ever found the other's copy: only the exported function names
matched, so the sibling check could see the pair only as `ALIASED`
([#1886](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1886), candidate 1).

## The BWJ robot

**The BWJ robot works under the GitHub account `maikel-bwj`** (#5303). Every claim, branch, commit and
comment it makes carries that account, so step 1 of
[`robot-machine`'s setup](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/skills/robot-machine/SKILL.md#setting-it-up) signs in as `maikel-bwj`,
and its owner types the password and two-factor code. Which PC is the robot, and what it must meet,
is `robot-machine`'s. Where it takes its work from is
[#5302](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5302), and lands beside this paragraph.

**A colleague who hands the robot a card through Asana carries the responsibility for the result**
(Maikel, December 28, 2026). No colleague has a GitHub account, so the robot asks nobody to approve a
pull request or a preview: it takes full control, from the issue to the merge into the trunk. Once the
card says the work has shipped, the colleague looks at the result as soon as possible and comments on the
card when it does not work. The rule in full is
[`robot-machine`'s](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/skills/robot-machine/SKILL.md#the-requester-owns-the-result).

## The skills

<!-- skills:plugin -->

| skill | when |
|---|---|
| [`report-issue`](skills/report-issue/SKILL.md) | a real issue has been found in a BWJ store repo -- files it on GitHub with its type and reach label, mirrors it to Asana (in `Filed`) as the colleague-facing variant, and writes the cross-links |
| [`asana-intake`](skills/asana-intake/SKILL.md) | a colleague's Asana task reaches development -- reads it, checks whether it is already filed or resolved (tracker, trunk, live branch), verifies the stated cause, decides the outcome and gives a readiness verdict; hands filing to `report-issue` and drafts any question in the chat, never posting it |
| [`asana-dave-todo-sweep`](skills/asana-dave-todo-sweep/SKILL.md) | the owner wants their own cards in the board's `1. Todo` triaged -- top to bottom, one at a time: `asana-intake`, an issue through `report-issue` (parked when not ready), the card moved to `2. In Progress` (also when the work lies outside the repo, without an issue) or straight to `3.` when it is already resolved; it builds nothing, and other people's cards and the other store's are left where they are |
| [`asana-dave-inprogress-sweep`](skills/asana-dave-inprogress-sweep/SKILL.md) | the owner wants their own cards in `2. In Progress` built -- top to bottom, only those whose issue in this repo is ready (open, unparked, not held by somebody else): `claim-issue`, `start-task`, the build, then shipped through `ship-pr` or parked for the owner's eye; it moves no card, since the issue's close does (#4679) |
| [`adopt-dkj-repo-workflow-bwj`](skills/adopt-dkj-repo-workflow-bwj/SKILL.md) | one-time setup in a store repo -- proposes the Asana config seam, checks the classification labels and scaffolds the sync log |
| [`build-backlog-page`](skills/build-backlog-page/SKILL.md) | the minor-backlog page needs refreshing -- reads the open, reach-labelled issues and shows each one's mirrored Asana task text, never the issue's own |
| [`publish-page`](skills/publish-page/SKILL.md) | a built page has to reach somebody outside the development work -- publishes it to the one worker both stores share, at an unguessable path, and verifies by reading the bytes back and fetching the public URL |
| [`publish-release-notes`](skills/publish-release-notes/SKILL.md) | a cut has just run and its note is committed -- builds the release-notes page, publishes it through `publish-page`, verifies the served bytes, and closes out on that URL; until then it says the page is still owed (#4610) |
| [`golive-block`](skills/golive-block/SKILL.md) | the work is shipped and the issue is about to close -- writes the paste-ready block with its go-live half: where the result can be seen, the next release day, and the live URL per market |
| [`prepare-release`](skills/prepare-release/SKILL.md) | release day is coming up -- stages it days ahead, read-only: the trunk's readiness, what is pending and the bump it makes, scores worth a second look, the theme push list by `live-preflight`'s own rules, an early drift read, the go-live obligations out of entry prose, the open pull requests, and the release-day runbook |
| [`go-live`](skills/go-live/SKILL.md) | release day in a Git-connected store, once the owner has given the go-live word: preflight, promotion PR opened and merged, live theme verified by content hash, app deployed or held, release cut, tasks told -- one command, the live-push marker on its line (#4402) |
| [`notify-live`](skills/notify-live/SKILL.md) | a release has just gone live, after the push and the cut -- tells the Asana task of every issue the release carried, and was told "visible with the release", that it is live now; a dry run until `-Post` |
| [`start-task`](skills/start-task/SKILL.md) | a store task starts -- cuts the branch through the shared `new-branch`, after refusing a missing Shopify CLI, a `sync/` or `dependabot/` name, an unknown prefix, a quote in the title and a base that is not the trunk; creates no preview theme |
| [`robot-watch`](skills/robot-watch/SKILL.md) | the robot machine should start a round only when there is a card to work -- a Windows task reads the board every minute and starts a paid `claude -p` round for one card; replaces the 15-minute robot tasks |
| [`move-asana-task`](skills/move-asana-task/SKILL.md) | an issue's Asana card (or a task GID) has to change section -- moves it to the section with a given stage code on the repo's own board only, found by the same code rule the CI runners use; has a dry run |

<!-- /skills:plugin -->

## What it expects from your repo -- the seam

Both chapters answer themselves out of your repo-owned `scripts/repo-config.ps1` -- the same file
`dkj-repo-workflow` already dot-sources.

**Chapter two needs exactly one function**, and it is the switch that turns the whole chapter on:

- `Get-ShopifySyncLogPath` -- where the log lives, repo-root-relative. Answer it `'.dkj/dkj-repo-workflow-bwj/SYNC-LOG.md'`
  in **both** repos. Leave it out and no log is written at all, which is the default every other
  Shopify consumer gets. The machinery is `dkj-specialists-shopify`'s, so it is already present; this answer is
  what asks it to run. `adopt-shopify-floor` lists it among the optional Shopify seams it writes into
  that file as commented guidance.

**Chapter one needs the Asana answers**, a set of functions in that same file. The `report-issue`
skill needs to know which workspace and project a mirrored task lands in:

- `Get-AsanaWorkspaceGid` -- the Asana workspace GID.
- `Get-AsanaProjectGid` -- the project a mirrored task is created in, and it has exactly one correct
  value: **the board the team reads**, because a task created anywhere else is on no board a colleague
  looks at.
- `Get-AsanaUserMap` -- **optional**: a hashtable of GitHub login to Asana user GID,
  `@{ 'some-login' = '1200000000000001' }`. The `asana-closed-message` workflow posts every comment with one
  person's token, so Asana credits them all to that person; its header therefore names the issue's
  assignees (`claim-issue` sets them) as *"-- Claude Code automation by <name>"* (#4664). A login named here
  becomes an @mention of that Asana user; a login not named stays the plain GitHub login; an issue with no
  assignee keeps the header unchanged. The workflow reads the function as **text**, never runs it
  (#3017), and takes only `'login' = 'digits'` pairs inside it. Leave it out and every assignee shows as
  their login.
- `Get-GoliveBlockApp` -- **optional**: the slug of the one GitHub App whose go-live block the
  `asana-closed-message` workflow may carry, `function Get-GoliveBlockApp { 'my-build-robot' }` (#5492). It
  is for a build robot whose pull request a person reviews and merges. The slug is the login without
  `[bot]`. The workflow reads the function as **text** (#3017), so its whole body must be that one quoted
  slug. Leave it out and no bot is trusted, as before.
  - **When its block counts:** a person merged the issue's own pull request, from a branch
    `<prefix>/<n>-...` of this repo into the default branch, since the issue's last reopen. A merge by a bot
    does not count, and neither does a pull request that was ever labelled `merge-when-green`, because
    `merge-on-green` merges under an owner's name.
  - **What it does not prove:** any other automation that merges with a person's token reads as that person.
    And the App may write or edit its block after the merge, so the merge approves the change, not the
    links in the block. Name an App only if you trust what it writes.
  - **Avoid `github-actions`:** every workflow in the repo posts under that name, one that quotes an
    outsider's text included.
- `Get-AsanaStageMap` -- which numbered section of the board each stage is. **Still read:**
  `report-issue` uses it to find the `Filed` section a new card lands in, and `asana-closed-message`
  reads `Completed`, `InReview` (#3248) and `InDevelopment` (#3562) for its closing ask and its two card
  moves. The other stages are only the board's sections a person moves cards through.
  **Optional**: leave it out and the built-in map is used, which is right only if your board happens to
  be numbered the same way.
- **Retired with the CI mirror (Dave, October 5, 2026):** `Get-GithubStatusMap` (with its
  `SubmitterPattern`) was read only by the mirror's stage sweep. Nothing reads it any more; a repo that
  still answers it can delete the answer.
- `Get-AsanaIssueFieldGid` and `Get-AsanaTypeFieldGid` -- the GIDs of the board's `Github Issue` and
  `Github Type` custom fields, so a mirrored task carries the issue URL and its kind (from the `bug`, `feature` or `research` label) from the
  moment it is created rather than waiting for somebody to type them in. **Both optional**, and
  `$null` -- the default -- is the common answer: most boards carry neither, and `report-issue`
  skips whichever is unset without saying anything. Where a board does carry one, leaving it unset is
  the state that costs something, because the field is then filled by hand or not at all.
- `Get-AsanaPrioFieldGid` -- the GID of the board's `Prio-Score` number field
  ([#4054](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4054)). Answered, every task
  `report-issue` creates carries a score from its `How urgent` line, and `guard-asana-mirror` refuses a
  mirror without one. **Optional**, `$null` by default: nothing is set and nothing is required.
- `Get-AsanaTypeOptionMap` -- the option **name** each kind label is written as on that `Type` field,
  for a board whose options are not called `Bug`, `Feature` and `Task`
  ([#3170](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/3170)). **Optional**, `$null` by
  default, which keeps those three names; a kind the map leaves out keeps its own.
- `Get-AsanaDefaultAssignee` -- the Asana user GID that a task `report-issue` **creates** is assigned
  to, or `'me'` for whoever's session files it, which names no account in the repo
  ([#4728](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4728)), so the card reaches that person's *My Tasks* rather than waiting unseen on the board
  ([#2877](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2877)). **Asked, not defaulted**
  ([#4623](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4623)): the adopt skill asks the
  owner for it, and the session check lists it as unanswered in a store that defines
  `Get-AsanaWorkspaceGid` but not this. Returning `$null` is the deliberate answer for an unassigned
  task, which is also what an unanswered seam does. A colleague's own task that the procedure moves keeps
  its assignee.
- `Get-AsanaReviewFollowers` -- a hashtable keyed by area (`seo`, `ux`, `cro`), each value one Asana user
  GID or an array of them, so the colleague who owns an area is a follower of a task `report-issue`
  **creates** from the start, when the finding touches that area
  ([#4442](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4442)). **Optional**, `$null` by
  default, which adds nobody; an area the map leaves out adds nobody. Followers only make sure the
  colleague sees it early: the build does not wait for their OK. A colleague's own task keeps its followers.
- `Get-ReachLabel` -- **the name GitHub stores for the reach label**, and the one function in this list
  that says nothing about Asana. The axis it carries is fixed and portable, defined for every repo running this workflow in
  [`RELEASES-portable.md`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/RELEASES-portable.md#the-same-scale-on-an-issue--the-reach-label)
  and applied to these two stores in [`WORKFLOW-portable.md`](WORKFLOW-portable.md#the-reach-label----the-reach-axis-carried-onto-issues);
  the string is yours, because a repo renames a label for its own colleagues without consulting a
  plugin. **Optional, default `minor`** -- so answer it only where your label is called something
  else, which since [#1870](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1870) means a
  store still carrying `tier-1` rather than one that has renamed. A consumer renaming that label on
  September 11, 2026 is what made this a seam rather than a literal
  ([#1841](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/1841)): `gh issue create` fails
  outright on a label the repo does not have, so the filing half broke loudly -- while
  `adopt-dkj-repo-workflow-bwj`, being strictly additive, would have quietly re-created `tier-1` beside it.
- `Get-ResolvesExemptMatchers` -- **which issues a merge must not close**, and the one function in this
  list that a `dkj-repo-workflow` gate reads directly rather than this plugin's own machinery. An issue with a
  mirrored task is closed by the shipping session once its PR has landed and the paste-ready block is on it (#4478), so `Closes #<n>` is the one
  thing its pull request must not carry -- and until inbound
  [#2120](https://github.com/DKJ-Solutions/dkj-claude-plugins/issues/2120) nothing read that rule at all.
  Answer it with the marker and task-link shapes above and `open-pr`'s resolves gate refuses a
  `-Resolves` naming such an issue, pointing at `-NoResolves`. **Optional, and unstated it is silent** --
  no matcher, no verdict, and not one extra `gh` call -- which is also what a repo outside this family
  gets.

`adopt-dkj-repo-workflow-bwj` **proposes** these, it never places them: they state what your repo *is*, and the
project may differ per brand. There is no CI half any more: nothing runs in `.github/`, so no repo
secret or variable is needed for the mirror.

**And the mechanism under [What this plugin owns](#what-this-plugin-owns) needs one answer of its own**,
in that same file. It belongs to no chapter, because a chapter is policy and this is the data half of a
shared lib:

- `Get-StorefrontMarkets` -- the markets this store serves, one row per market, each carrying `Market`
  (the label), `Domain` (the host, no scheme and no trailing slash) and `PathPrefix` (`''` for a market
  at the domain root, otherwise `'/de'`-shaped). Order is display order and the first row is the
  primary market. **Required** by
  [`scripts/lib/market-urls.ps1`](scripts/lib/market-urls.ps1) and by nothing else, so a repo that
  does not build storefront URLs leaves it out; where it is needed and missing, every function in that
  lib refuses by name rather than inventing a table. Read it off the live storefront's public hreflang
  set rather than from memory when a market is added or removed -- both stores' original copies
  recorded that instruction, and it is the reason neither table had silently rotted.

- `Get-BwjPagesConfig` -- the shared pages worker: `Worker`, `AccountId`, `NamespaceId` and
  `BaseUrl`. **Required** by [`publish-page`](skills/publish-page/SKILL.md) and by nothing else, and
  it is the one seam in this list whose answer is **identical in both stores** -- that identity is
  what *one worker for both* means. It is a seam rather than four literals in the plugin because this
  plugin ships from a **public** repository and a store repo does not: the boundary it draws is
  confidentiality, not configurability, which is the opposite of `Get-StorefrontMarkets` above.
  **The Cloudflare API token is deliberately NOT part of it** -- it is read from
  `CLOUDFLARE_API_TOKEN` in the environment, because a seam answer is committed by construction and a
  committed write token to an account is a different class of thing from an id that only identifies
  one.
  **How it reaches the environment on every machine** (#4626): put it, with `ASANA_PAT`, in a
  cloud-synced file -- `%OneDrive%\.dkj\secrets.env` by default, or wherever a user-level
  `DKJ_SECRETS_FILE` points -- as `KEY=value` lines. `dkj-repo-workflow`'s
  `secrets-env-sessioncheck` loads exactly those two keys from it into the session at every start
  (through `CLAUDE_ENV_FILE`, so the Bash tool's commands see them), lets the file win over a stale
  machine variable, and names which keys are present or missing without ever printing a value. A file
  inside a git working tree is refused. The cost: the two tokens are ambient to every Bash command, so
  the allow-list stays at what a shared script reads.

## Enabling it

An ordinary plugin change: enable `dkj-repo-workflow-bwj` in `.claude/settings.json` alongside `dkj-specialists-alpha`
and `dkj-repo-workflow`, then run [`adopt-dkj-repo-workflow-bwj`](skills/adopt-dkj-repo-workflow-bwj/SKILL.md) once for
chapter one, and answer `Get-ShopifySyncLogPath` for chapter two.

**Chapter two needs no skill of its own** -- its one adopt step, scaffolding `.dkj/dkj-repo-workflow-bwj/SYNC-LOG.md`
with its masthead, rides along inside `adopt-dkj-repo-workflow-bwj`'s run rather than getting a second skill for a
single file. There is still no CI to wire: the folder and the file exist from that run on, and every
sync after it prepends. See [`SYNC-LOG-portable.md`](SYNC-LOG-portable.md#where-the-record-lives) for
why scaffolding it unconditionally at adopt time is what removes the old ambiguity rather than
reintroducing it.

Disabling the plugin removes nothing it already wrote to your repo -- the config and
the sync log stay, and so do the workflows adopt copied into `.github/`. Delete `.github/workflows/asana-closed-message.yml` to stop the closed, on-hold and reopened messages and the first writes of a newly linked task, `asana-prio-label.yml` to stop the prio sync, and `asana-open-section.yml` to stop the open-section sweep (and, in a store adopted before #4351, the `.github/scripts/asana-*.ps1` copy beside each). Any `asana-mirror` workflow an earlier adopt copied stays as well (the plugin no longer ships it, and a repo that still has the two files can delete them); the skills and the pages that explain them stop.
