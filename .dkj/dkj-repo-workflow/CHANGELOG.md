# Changelog

## [Unreleased]

**17 / 19 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4618-migrate-team-family · 20261130-175539Z

`migrate-team-family.ps1`, in the `sync-roster` skill, moves a repo from the old team-family names to
the new ones in one command. It moves the seam folder, rewrites the plugin keys in
`.claude/settings.json`, the `@`-imports and the agent and skill names in the roster and lenses, checks
that every import resolves, and prints the install lines. It is a dry run unless `-Apply`, and the
deprecated `dkj-subagents-*` stubs name it. This is step 3 of #4618.

**Score:** 4

#### What makes this deploy extra special

This is the command the 8.0.0 must-do list names. Run it on a branch from the root of the repo,
straight from the marketplace clone (`$HOME/.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/migrate-team-family.ps1`),
first without `-Apply`. A repo whose seam still sits in `.claude/specialists/` is moved in the same run.
Read the diff before committing: every line naming `dkj-subagents` is rewritten, prose that records it
as history included.

**Score:** 4

#### Pull Request

Add migrate-team-family: move a consumer from dkj-subagents to dkj-specialists (#4618 step 3)

Plugins: dkj-specialists-developers

[PR #4642](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4642)

---

### DEPLOY: feat/4618-rename-team-family · 20261130-170306Z

The specialist team family is renamed from `dkj-subagents` to `dkj-specialists`: the five team plugins,
their folder `plugins/dkj-specialists/`, the seam folder `.dkj/dkj-specialists/`, and the shared agent-def
blocks (`specialist-shared`). The old names stay listed for one release as deprecated stubs. A stub carries
no specialists, only a session notice that names the migration command. This is step 2 of #4618.

**Score:** 5

#### What makes this deploy extra special

**Every repo that runs the specialists has to act once, on a branch, after it takes this update.** The
team plugins have new names, so the `dkj-subagents-*` keys in `.claude/settings.json` now load a stub
that carries no specialists, and the `SPECIALISTS.md` import of Chris loads a notice instead of his body.
Nothing breaks silently: each stub says so at session start. What to do, in order:

0. Refresh the marketplace clone: `claude plugin marketplace update dkj-marketplace`.
1. Run the migration on a branch, a dry run first: `migrate-team-family.ps1` in the `sync-roster` skill
   of `dkj-specialists-developers` (the stub prints the full path). It rewrites the `enabledPlugins` keys,
   the absolute `@`-imports, the seam folder `.dkj/dkj-subagents/` to `.dkj/dkj-specialists/` with its
   `CLAUDE.md` import and roster path, and the quoted agent and skill names in the lenses and roster.
2. Install the new names: `claude plugin install dkj-specialists-alpha@dkj-marketplace --scope project`,
   the same for `dkj-specialists-developers` and every add-on team the repo enables. Then remove the
   `dkj-subagents-*` installs.
3. Rewrite any `permissions.allow` pattern that names `dkj-subagents`. An old pattern matches nothing,
   so the call starts asking for permission again.
4. Check that every `@`-import resolves: `check-roster-sync` names a dead one, which Claude Code skips
   silently.
5. In the Claude App, reinstall `dkj-specialists-alpha` in place of `dkj-subagents-alpha`.

**Score:** 5

#### Pull Request

Rename the team family dkj-subagents to dkj-specialists in the source (#4618 step 2)

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4641](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4641)

---

### DEPLOY: feat/4623-asana-assignee-decide-seam · 20261130-124323Z

The script-contract check gains a record that applies only where a named function is defined
(`AppliesWhen`, the inverse of `AnsweredBy`), and uses it for `Get-AsanaDefaultAssignee`: in a repo that
defines `Get-AsanaWorkspaceGid` and not the assignee, the session check now lists it under
`[UNANSWERED]`. Every other repo sees nothing new, and the generic config blueprint does not carry it.
`adopt-dkj-repo-workflow-bwj` asks for the assignee instead of placing `$null` (#4623).

**Score:** 2

#### What makes this deploy extra special

For a BWJ store maintainer: a store whose Asana tasks land on nobody is now told so at every session
start, until the store names an assignee or answers `$null` on purpose.

**Score:** 2

#### Pull Request

Make an unanswered Get-AsanaDefaultAssignee loud: a scoped 'decide' seam, and adopt asks for it

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4636](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4636)

---

### DEPLOY: feat/4618-team-family-name-compat · 20261130-121342Z

The scripts now accept the specialist team family under both its current name `dkj-subagents` and its
coming name `dkj-specialists`: plugin names, the umbrella folder and the `.dkj/` seam folder, new name
first. Nothing is renamed and nothing new is written. This is step 1 of #4618, so the coming rename does
not break a consumer that updates before it migrates.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Accept dkj-specialists beside dkj-subagents for the team family and seam (#4618 step 1)

Plugins: dkj-repo-workflow, dkj-subagents-developers, dkj-subagents-shopify

[PR #4637](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4637)

---

### DEPLOY: feat/4638-lifehub-vault-task-skills · 20261130-114637Z

Three new lifehub skills run the daily task jobs on a markdown vault as well as on Notion:
[`task-phases`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/task-phases/SKILL.md) moves
open cards forward along the Fase timeline and copies a finished yearly card to next year,
[`tasks-to-dossier`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/tasks-to-dossier/SKILL.md)
dates a finished card and logs it in its dossier, and
[`inbox-sync`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sync/SKILL.md) makes one
card per mail that asks for action, deduplicated on Mail ID. In a vault, a card with a Dossier is now
also listed on that dossier file (#4638).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner whose Tasks moved to a vault can cut each job's personal settings file back to paths,
names and labels, because the procedure now arrives with the plugin. Each settings file is named for the
new skill (`Instellingen task-phases`, `Instellingen tasks-to-dossier`, `Instellingen inbox-sync`).

**Score:** 3

#### Pull Request

lifehub: agenda-taken, taken-naar-dossier and inbox-sync as plugin skills

Plugins: dkj-subagents-lifehub

[PR #4640](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4640)

---

### DEPLOY: fix/4625-note-lists-told-audience-na · 20261130-114122Z

A cut that drafts the audience note in task form now names, in its `LEFT OUT OF THIS SECTION`
comment, every entry outside the audience tier whose PR carries a solved, task-linked issue:
`<name> -- audience N/A -- notify-live still tells its task: #n`. Before, notify-live told those
requesters while the note neither listed them nor said it had left them out. Nobody stops being
told. notify-live's skill page no longer claims the note and the tasks agree.

**Score:** 2

#### What makes this deploy extra special

For the owner of a BWJ store: the draft release note now shows which requesters `notify-live` will
tell about work the note leaves out. Before, you only found out after posting, when the two disagreed.

**Score:** 2

#### Pull Request

Audience note lists each audience-N/A entry notify-live still tells

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4634](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4634)

---

### DEPLOY: docs/4608-always-loaded-pr-review · 20261130-112650Z

Sebastian's repo lens now names the always-loaded files outside `.claude/` (the root `CLAUDE.md`,
the constitution files, `.claude/rules/this-repo.md` and the `.dkj/dkj-subagents/` seam) as guarded by
PR review rather than by a permission prompt. It also records why no `.github/CODEOWNERS` covers
them: a required code-owner review would stop the open-merge-fold movement on every PR that touches
them.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Sebastian's lens: always-loaded files outside .claude/ are guarded by PR review

[PR #4632](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4632)

---

### DEPLOY: feat/4612-cut-refuses-without-notes-login · 20261130-112110Z

Before this, a BWJ store's cut could tag a release whose release-notes page could not be published from this
machine: the login check only advised, days ahead. Now a cut that owes the notes page refuses before its gates
until a publish route is proven (`CLOUDFLARE_API_TOKEN`, or `! npx wrangler login`, which only a person can
type). `prepare-release` names a refused login as a BLOCKER for the day (#4612).

**Score:** 2

#### What makes this deploy extra special

For a BWJ store maintainer: a release cut now stops at its start, rather than after the tag, when this machine has no Cloudflare login for the release-notes page, and it says the one line to type.

**Score:** 3

#### Pull Request

BWJ store cut refuses to start until the release-notes publish login is proven

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4630](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4630)

---

### DEPLOY: fix/4622-kv-readback-waits-for-propagation · 20261130-110757Z

`publish-page` no longer refuses a release-notes republish just because Cloudflare KV is still showing a
page's previous version. It uploads every page first, then checks each one again every 10 seconds for up
to 90 seconds. If a page is still wrong after that, the refusal names every page that is not proven, so
the overview page is never silently left behind.

**Score:** 3

#### What makes this deploy extra special

A BWJ store's release day republishes the notes after the hand-written pass, and that overwrite was
exactly the case that failed: the run threw on the changed release page, left the index unwritten, and
told the owner not to send a link that was, a minute later, correct. Now that run passes on its own, and
the next tool call can share the link.

**Score:** 3

#### Pull Request

publish-page: the KV read-back waits out propagation, and every key is uploaded before any is judged

Plugins: dkj-repo-workflow-bwj

[PR #4629](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4629)

---

### DEPLOY: feat/4633-notify-live-urgent-push · 20261130-105616Z

`notify-live` gains a route for an urgent push outside the release: `-Issue <n>[,<n>] -LiveSince
<yyyy-MM-dd>` names the issues that push put live instead of a release range, and tells each owed task
*"is now **live** (since <day>), ahead of the planned release."* The verdict and the marker are the
range run's own, so the next cut's run skips a task already told rather than telling it again a week
late under the wrong version.

**Score:** 3

#### What makes this deploy extra special

A store that pushes urgently outside its release can now tell the Asana requester the day it went live,
with one command, instead of a hand-written comment the next cut would contradict.

**Score:** 3

#### Pull Request

notify-live tells a task its issue went live in an urgent push outside the release

Plugins: dkj-repo-workflow-bwj

[PR #4635](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4635)

---

### DEPLOY: fix/4620-notes-publish-refuses-draft · 20261130-104202Z

`publish-page -Kind notes` (dkj-repo-workflow-bwj) now refuses to publish while any release note in
the set still carries the cut's `<!-- DRAFT. ... -->` comment. The refusal names each such note
(`3.x/3.3.0.md`) and the way out, and a `-DryRun` shows it too. The builder still renders drafts, so
Admin keeps showing them for review. See #4620.

**Score:** 1

#### What makes this deploy extra special

For a BWJ store maintainer: an unedited release-note draft can no longer go out on the public
notes page by accident. The publish stops, names the note, and says to finish the hand-written pass
first. Until now, raw issue titles and internal test items reached everyone holding the link.

**Score:** 3

#### Pull Request

BWJ notes publish refuses an audience note that still carries the cut's DRAFT marker

Plugins: dkj-repo-workflow-bwj

[PR #4628](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4628)

---

### DEPLOY: feat/4626-cloud-secrets-env · 20261130-102759Z

Every session now loads `ASANA_PAT` and `CLOUDFLARE_API_TOKEN` from a cloud-synced
`%OneDrive%\.dkj\secrets.env` (or the file `DKJ_SECRETS_FILE` names) at start, so a machine no longer
needs them set by hand and a stale machine token is overridden by the current one. The session start
names which keys are loaded, which come from the machine instead, and which are missing -- never a value.
A secrets file inside a git working tree is refused.

**Score:** 2

#### What makes this deploy extra special

For anyone who runs the Asana or publish-page steps on more than one machine: the tokens come from one
synced file, so the expired-token and missing-token failures of a release day stop recurring, with no
per-machine setup.

**Score:** 3

#### Pull Request

Load the workflow's tokens from a cloud-synced secrets file at session start

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4631](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4631)

---

### DEPLOY: fix/4623-report-issue-names-unassigned · 20261130-101351Z

`report-issue` now says when a task it created landed on nobody, and names the unanswered
`Get-AsanaDefaultAssignee` seam as the reason, instead of staying silent (#4623). A store that never
answered that seam sees the gap the first time it files, rather than when someone asks why a card is on
nobody's desk.

**Score:** 2

#### What makes this deploy extra special

For a BWJ store maintainer: the filing receipt now names an unassigned Asana task and the seam to answer.

**Score:** 2

#### Pull Request

report-issue names a task it created unassigned

Plugins: dkj-repo-workflow-bwj

[PR #4627](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4627)

---

### DEPLOY: feat/4610-bwj-cut-ends-on-notes-page · 20261130-094735Z

A cut that drafts a release note, in a repo that answers `Get-BwjPagesConfig`, no longer prints the
"session can be cleared" receipt. It ends on *"The release-notes page is still OWED"* and names the new
`dkj-repo-workflow-bwj` skill `publish-release-notes`. That skill checks that the note commit
`release: vX.Y.Z release notes` exists after the tag and is pushed, that the tree is clean and
that the publish login works, builds the page without
`-Worker`, publishes it through `publish-page -Kind notes`, and leads its close-out with the verified
URL. Any other ending says the page is still owed and prints the command that finishes it. The
script-contract check takes a new optional record field, `AnsweredBy`. `Get-ReleasePageWorkerName`
names `Get-BwjPagesConfig` there, so a BWJ store is no longer told the worker seam is unanswered.

**Score:** 3

#### What makes this deploy extra special

For the owner of a BWJ store: a release day now ends on the release-notes link to share with
colleagues, published and checked, instead of four manual steps after a receipt that already said
"cleared". The session check also stops listing `Get-ReleasePageWorkerName` as an open question in
a store.

**Score:** 4

#### Pull Request

BWJ store cut session ends on the published release-notes page

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj

[PR #4624](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4624)

---

### DEPLOY: fix/4617-checks-read-job-token · 20261130-093434Z

The merge-on-green sweep now reads a pull request's checks with the workflow's own job token, so a
fine-grained PAT stored as `FOLD_PUSH_TOKEN` only has to write, plus read Actions and Issues. #4447 had
asked for a Checks scope on that PAT, which GitHub does not offer on a fine-grained token at all.

**Score:** 3

#### What makes this deploy extra special

In a private repository the sweep could not merge a green pull request with any fine-grained PAT,
because no settable scope let it read check runs. A runner adopted from this release on reads them with
the job token. An existing runner needs one line, `SHIP_CHECKS_TOKEN: ${{ secrets.GITHUB_TOKEN }}`, under
its Ship it step's `env:`, and re-running `adopt-ci-floor` names a runner that lacks it.

**Score:** 4

#### Pull Request

merge-on-green reads checks with the job token, since a fine-grained PAT has no Checks permission

Plugins: dkj-repo-workflow

[PR #4621](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4621)

---

### DEPLOY: fix/4613-preview-sweep-before-push · 20261130-091918Z

The preview sweep that the runbook moves in front of the preflight at or near the theme limit now runs as
`sweep-preview-themes -BeforePush`, and takes only previews an earlier release already took live: a preview
goes only when the trunk's first-parent history names its branch merged at or before the last `vX.Y.Z` tag.
This release's own previews are held with their reason until the after-push sweep, which is unchanged. That
matches the live guard's definition of spent ("merged and, if pushed, already live"). A squash-merged
branch names none and stays held, and an unreadable tag list or history refuses `-Execute`. Where only this release's
previews remain, the run, the preflight and the runbook name the way out: free a slot by hand.

**Score:** 2

#### What makes this deploy extra special

A store at or near its theme limit no longer gets told to sweep previews the live guard then refuses to
delete: the runbook's step 0 now names a sweep that only takes an earlier release's leftovers, and says to
free a slot by hand when that is not enough.

**Score:** 3

#### Pull Request

The preview sweep before a live push removes only previews an earlier release already took live

Plugins: dkj-repo-workflow-bwj, dkj-subagents-shopify

[PR #4619](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4619)

---

### DEPLOY: fix/4611-go-live-verify-json-equal · 20261130-090146Z

go-live's verify step reads a JSON theme file Shopify rewrote as live, so a store release no longer
stalls on a 15-minute poll that cannot pass (#4611).

**Score:** 2

#### What makes this deploy extra special

A BWJ store's go-live no longer burns its 15-minute verify poll on JSON templates and section groups
Shopify rewrote: a file equal as JSON, or equal but for settings Shopify dropped at their schema
default, counts as live and is named in a `NOTE`, so `-AcceptUnverified` is left for files that
really differ (#4611).

**Score:** 3

#### Pull Request

go-live verify: accept JSON templates Shopify rewrote

Plugins: dkj-repo-workflow-bwj

[PR #4616](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4616)

---

### DEPLOY: feat/4609-prepare-release-notes-url-summary · 20261130-084805Z

`prepare-release`'s `== summary ==` now leads with a `NOTES URL` line, the audience release-notes page's
shareable link, whatever else the run reports, and the skill page has the preparation close-out relay it
([`prepare-release`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/skills/prepare-release/SKILL.md), #4609).

**Score:** 2

#### What makes this deploy extra special

A BWJ store owner preparing a release gets the shareable release-notes link in the preparation close-out,
even when the publish login is still missing. Until now it appeared only inside runbook step 9, and the
close-out went out without it.

**Score:** 3

#### Pull Request

prepare-release: print the audience release-notes URL in the summary

Plugins: dkj-repo-workflow-bwj

[PR #4615](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4615)

---

### DEPLOY: feat/4607-specialists-seam-to-dkj · 20261130-082653Z

The specialists seam moves from `.claude/specialists/` to `.dkj/dkj-subagents/`, out of Claude Code's
protected path, so editing a lens or the roster no longer prompts for permission. Every shared reader
still finds the old folder, and the `roster-sessioncheck` hook names the one command that moves it,
`move-seam.ps1` in the
[`sync-roster`](../../plugins/dkj-specialists/dkj-specialists-developers/skills/sync-roster/SKILL.md) skill
(#4607).

**Score:** 3

#### What makes this deploy extra special

A consumer's specialists folder leaves `.claude/` with one command, and from then on a lens or roster
edit no longer stops for a permission prompt that no allow rule could pre-approve. Nothing breaks before
the move: the old folder keeps working until you run it.

**Score:** 3

#### Pull Request

Move the specialists seam to .dkj/dkj-subagents/

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-subagents-alpha

[PR #4614](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4614)

---

