# Changelog

## [Unreleased]

**13 / 15 minor entries** <!-- pending-tally -->

### DEPLOY: fix/4726-reach-card-recently-closed · 20261202-164200Z

`closed-message-sessioncheck` now also reports a mirror-labelled issue with no Asana card when it was
closed in the last 14 days, on a line of its own. Until now finding 6 read open issues only, so an issue
filed and closed inside one session never had its missing card reported at any session start.

**Score:** 2

#### What makes this deploy extra special

In a BWJ store repo, an issue that slipped past `report-issue` and was closed the same day now shows up
at the next session start, so the colleague who follows the label can still get a card.

**Score:** 2

#### Pull Request

closed-message-sessioncheck reports a missing Asana card on recently closed mirror-labelled issues too

Plugins: dkj-repo-workflow-bwj

[PR #4729](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4729)

---

### DEPLOY: feat/4728-asana-assignee-me · 20261202-160711Z

`Get-AsanaDefaultAssignee` may now be answered with `'me'` (#4728): `report-issue` passes it unchanged,
and the Asana API assigns the created card to whoever's session files it. That is how a public repo
assigns the filer without naming an account; this repo now answers it that way.

**Score:** 2

#### What makes this deploy extra special

A BWJ store owner whose repo must not name a person's account can answer the assignee seam with `'me'`,
so a card `report-issue` creates lands in the filer's *My Tasks* instead of unassigned on the board.

**Score:** 2

#### Pull Request

Answer the Asana assignee seam with 'me' so bwj cards land on the filer

Plugins: dkj-repo-workflow-bwj

[PR #4730](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4730)

---

### DEPLOY: feat/4724-routines-file-hub-issues · 20261202-155335Z

The unattended lifehub routines (`agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`,
`ai-radar`) now file a finding about the hub in the hub's Issues store instead of leaving it in a report
nobody reads, and a run that cannot do its work at all files that too, deduplicated on an open issue for
the same cause. The rule is written once, in the new `hub-findings.md` beside `settings-lookup.md`, and
each routine's report names the issues it filed or updated.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner whose routines run on a schedule now sees a broken or silently stopped routine in the
Issues view, where `obsidian-issues-sweep` picks it up, instead of finding out only when the data has
drifted.

**Score:** 3

#### Pull Request

Unattended lifehub routines file hub findings as hub issues

Plugins: dkj-specialists-lifehub

[PR #4727](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4727)

---

### DEPLOY: feat/4723-orchestrator-hub-issues · 20261202-153845Z

The orchestrator persona now carries the life hub filing rule (#4723): in a hub whose settings name an
Issues store, a finding about the hub goes there, from the main thread too, and is cited by its number.
Until now only the six lifehub subagent definitions carried it.

**Score:** 2

#### What makes this deploy extra special

A life hub owner whose session works in the main thread now gets hub findings filed in the hub's
Issues store rather than left in a reply or sent to the repo tracker.

**Score:** 2

#### Pull Request

The orchestrator carries the hub-issues filing rule

Plugins: dkj-specialists-alpha

[PR #4725](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4725)

---

### DEPLOY: feat/4719-notebook-accept-trail · 20261202-151720Z

`accept-notebook -Apply` is the owner's act only in prose, so the `notebook-sessioncheck` session check
now lists every recent notebook acceptance (each commit among the last 200 on the trunk that changed the
accepted file, whatever its subject) with its date and author. An acceptance nobody meant to make is visible at the next session start, ready to revert
(#4719).

**Score:** 2

#### What makes this deploy extra special

In a repo that keeps specialist notebooks, every session start now shows who accepted which notebook
recently. It prevents a failure that has not happened yet: an acceptance a session made without the
owner's word staying unseen.

**Score:** 1

#### Pull Request

notebook-sessioncheck lists recent notebook acceptances with their author

Plugins: dkj-repo-workflow

[PR #4722](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4722)

---

### DEPLOY: fix/closed-line-wording · 20261202-144800Z

The closed comment the automation posts on an Asana task read *GitHub issue owner/repo#n is now closed: this Asana task is now in review.*, with the reopen sentence on a line of its own: two "now"s in one sentence, and a line break in the middle of one thought. It now reads *GitHub issue owner/repo#n is closed: this Asana task is now in review. It can be reopened anytime when something is still not working as expected.*, on one line. Every closed line (cancelled, on hold, pending, research, measurement) says *is closed*; only the reopen sentence moves up, because the other forms' second lines introduce the sections under them. Nothing reads the old wording back: the block parser still drops a closed line by its *GitHub issue* opening, so blocks already posted keep folding.

**Score:** 1

#### What makes this deploy extra special

A colleague reading the Asana task sees the cleaner sentence, but nothing they do changes.

**Score:** N/A

#### Pull Request

The Asana closed line says 'is closed' and keeps the reopen sentence on the same line

Plugins: dkj-repo-workflow-bwj

[PR #4721](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4721)

---

### DEPLOY: feat/4717-specialist-notebook · 20261202-122453Z

A specialist can now be tuned from a **notebook** in the repo's vault, without a branch + PR per
adjustment. A repo names the folder with `Get-SpecialistNotebookDir`; the owner edits
`<group>-<id>[-<name>].md` there; the `notebook-sessioncheck` shows every change line by line before it
counts; and the new `accept-notebook` skill accepts it, as the constitution's **fourth bounded trunk
exception**: one commit touching `.dkj/dkj-specialists/notebooks-accepted.json` alone. A specialist reads
only the accepted copy, as preferences that never loosen a rule: every subagent def says so.

**Score:** 3

#### What makes this deploy extra special

For a repo that keeps a vault, the prompt-result-adjust loop on one specialist's behaviour no longer pays
a branch, CI and a merge per step. A repo without one sees no change: no seam means no notebooks.

**Score:** 3

#### Pull Request

A per-specialist notebook in the vault, accepted as a fourth trunk exception

Closes #4717

Plugins: dkj-repo-workflow, dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-ecomm, dkj-specialists-lifehub, dkj-specialists-shopify

[PR #4720](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4720)

---

### DEPLOY: feat/4713-specialist-anatomy-page · 20261202-104512Z

The product site has a wiki page, `/plugins/dkj-specialists/anatomy`, that sets the five files of one specialist side by side: what each is, who reads it, when, where it lives and who changes it, the three differences readers mix up most, and why the knowledge pages exist. Its one source is a note in the owner's lifehub vault (`LIFEHUB_VAULT`, else the Obsidian vault under Documents), read on every request, so no copy lives in this tree to drift from it; without the vault the page says so.

**Score:** 2

#### What makes this deploy extra special

N/A: the product site is this repo's own development server, not something a consumer runs.

**Score:** 1

#### Pull Request

Info page mapping subagent def, manual, persona, knowledge and lens


Closes #4713

[PR #4718](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4718)

---

### DEPLOY: docs/4712-persona-lens-path · 20261202-102655Z

The teams README's "Persona templates" paragraph named the persona lens by its retired spelling
`<group>-<id>-extension.md`; it now names `specialist-<group>-<id>-lens.md`, matching the consumers
README and every lens in the tree
([#4712](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4712)).

**Score:** 1

#### What makes this deploy extra special

A wording fix in a README a subscriber rarely reads; nothing they run changes.

**Score:** N/A

#### Pull Request

Teams README names the persona lens by its current spelling

[PR #4715](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4715)

---

### DEPLOY: feat/4709-retire-vault-lens · 20261202-101332Z

The vault lens (`specialist-<id>-vault-lens.md`), added in #4702, is retired before it reached a release: the README section, the line every subagent def carried and the roster check's optional lens kind are gone. Rules for working in a vault belong in that vault's own house rules, which every writer there reads.

**Score:** 2

#### What makes this deploy extra special

N/A: the vault lens never shipped in a release, so no consumer loses anything on update.

**Score:** 1

#### Pull Request

Retire the vault lens shape

Closes #4709

Plugins: dkj-repo-workflow, dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-ecomm, dkj-specialists-lifehub, dkj-specialists-shopify

[PR #4716](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4716)

---

### DEPLOY: fix/4710-reviews-readiness-check · 20261202-095859Z

`github-issues-sweep-reviews` step 2 runs `check-branch-entry.ps1` and reads the step list on each
branch before step 3 records the approval
([#4710](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4710)).

**Score:** 2

#### What makes this deploy extra special

`/github-issues-sweep-reviews` no longer approves a branch that cannot ship. Where an issue carries
`awaiting-review-dev` but its branch still has open steps or an unwritten changelog entry (a label set
by hand, for instance), the pass holds it out before recording any approval. It names what is
unfinished, takes the label off, and the next `github-issues-sweep` picks the issue up and finishes it.
Before, the owner's run recorded the approval anyway and then hit a refused ship.

**Score:** 2

#### Pull Request

github-issues-sweep-reviews checks a branch is shippable before it records the approval

Plugins: dkj-repo-workflow

[PR #4714](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4714)

---

### DEPLOY: feat/4708-rename-roster-dkj-specialists-md · 20261202-090139Z

The roster inclusion in this repo is now `.dkj/dkj-specialists/dkj-specialists.md`; every shared reader, the bootstrap and the teardown name it after the family, and tests pin both the new name and the fallback to the old one.

**Score:** 2

#### What makes this deploy extra special

The specialist roster a consumer carries is renamed from `.dkj/dkj-specialists/SPECIALISTS.md` to `dkj-specialists.md`, in line with the lower-case files beside it. Nothing breaks on update: the old name keeps loading, and `roster-sessioncheck` prints a `[RENAME]` line with the one command that renames the file, its `CLAUDE.md` import line, the repo-config path and the links to it together (`sync-roster/rename-roster.ps1 -Apply`, on a branch). A fresh `specialists-init` writes the new name.

**Score:** 3

#### Pull Request

Rename the consumer roster SPECIALISTS.md to dkj-specialists.md

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

[PR #4711](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4711)

---

### DEPLOY: feat/claude-code-automation-header · 20261202-082221Z

The header these scripts and skill pages hand to Asana changed in the source; tests and docs follow it.

**Score:** 2

#### What makes this deploy extra special

Every Asana comment the BWJ automations post (the closed, on-hold and reopened messages, the go-live block, `report-issue`'s created comment) now opens with *"— Claude Code automation 🤖"* instead of *"— GitHub automation 🤖"*, so colleagues read who actually writes them. Comments already posted keep the old header.

**Score:** 2

#### Pull Request

Asana comments sign as Claude Code automation instead of GitHub automation

Plugins: dkj-repo-workflow-bwj

[PR #4707](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4707)

---

### DEPLOY: feat/4705-vault-only-settings · 20261202-081133Z

A lifehub consumer can now declare **`settings source: vault only`** in its own facts, and its skills then
read their settings from the vault alone: a missing `Instellingen <skill>.md` stops the skill with one
line instead of falling back to a stale Notion page
([settings-lookup.md](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/settings-lookup.md),
[#4705](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4705)). Without that fact the Notion
fallback stands.

**Score:** 2

#### What makes this deploy extra special

A repo that moved off Notion can no longer run a skill on archived settings by accident.

**Score:** 2

#### Pull Request

A consumer can declare its vault the only settings source

Plugins: dkj-specialists-lifehub

[PR #4706](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4706)

---

### DEPLOY: feat/4702-vault-lens · 20261202-074815Z

A specialist can now carry a **vault lens** beside its repo lens, for a second place its repo works in
such as an Obsidian vault: `.dkj/dkj-specialists/lenses/specialist-<group>-<id>-vault-lens.md`, read only
in a turn that works in the vault ([README](../../plugins/dkj-specialists/README.md#the-manual-portable-craft--repo-lens),
[#4702](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4702)). It is optional: the roster check
never requires one and never takes it for the repo lens, and an orphaned one is reported like any lens file.

**Score:** 2

#### What makes this deploy extra special

A repo whose specialists also work in a vault gets a place for that vault's knowledge per specialist,
without a new concept and without any cost in a turn outside the vault.

**Score:** 2

#### Pull Request

A vault lens beside the repo lens

Plugins: dkj-repo-workflow, dkj-specialists-alpha, dkj-specialists-developers, dkj-specialists-ecomm, dkj-specialists-lifehub, dkj-specialists-shopify

[PR #4704](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4704)

---

