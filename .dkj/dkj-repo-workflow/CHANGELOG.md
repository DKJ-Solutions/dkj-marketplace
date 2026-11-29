# Changelog

## [Unreleased]

**11 / 12 minor entries** <!-- pending-tally -->

### DEPLOY: feat/4575-github-issues-sweep · 20261129-141627Z

The three sweep skills are now `github-issues-sweep`, `github-issues-sweep-decisions` and `github-issues-sweep-reviews`, so the name says which tracker a sweep works off now that a Notion sweep is on its way (#4569). Every script, test and doc that named them follows, and Admin's logbook keeps cutting runs recorded under the old names.

**Score:** 2

#### What makes this deploy extra special

Whoever runs a sweep types `/dkj-repo-workflow:github-issues-sweep` (and `-decisions`, `-reviews`) from this release on. The old commands still work for one release as redirects that say so, and go in the release after (#4576).

**Score:** 3

#### Pull Request

Rename the issues-sweep skills to github-issues-sweep

Plugins: dkj-repo-workflow

[PR #4577](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4577)

---

### DEPLOY: feat/4571-provider-neutral-cloud-store · 20261129-140430Z

Inside this repo a skill is renamed and the rule that points at it is reworded.

**Score:** 1

#### What makes this deploy extra special

The "what belongs in git" rule no longer names OneDrive as the one place user content goes: it names a synced cloud store (OneDrive, Google Drive or another synced folder), and a repo states which in its own facts. The skill that moves the data is now `move-data-to-cloud`, with the store root per provider as a seam; `move-data-to-onedrive` still answers for one release as a pointer to it, and goes in the release after (#4571).

**Score:** 2

#### Pull Request

The what-belongs-in-git rule and its skill name any cloud store, not OneDrive

Plugins: dkj-repo-workflow-dkj, dkj-subagents-developers, dkj-subagents-lifehub

[PR #4574](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4574)

---

### DEPLOY: feat/4566-hub-issues-filing · 20261129-135001Z

The six life hub specialists now carry a shared block, `hub-issues-tracker`, saying that a hub keeping
its own Issues database is the tracker for findings about the hub itself: filed without asking,
searched first, one problem per row, closed with a status, a reason and a date. A finding about the
repo, a script or a skill keeps the repo's tracker.

**Score:** 2

#### What makes this deploy extra special

A life hub whose settings name an Issues database (in Notion, say) gets its findings filed there by the
specialists rather than left in a reply or a review page. The hub names the database and its property
names in its own settings; a hub that names none keeps working as before.

**Score:** 3

#### Pull Request

Life hub specialists file findings in the hub's Issues database

Plugins: dkj-subagents-lifehub

[PR #4573](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4573)

---

### DEPLOY: feat/4569-notion-issues-sweep · 20261129-134456Z

Inside this repo one lifehub skill is added.

**Score:** 1

#### What makes this deploy extra special

A life hub gains `notion-issues-sweep`: it walks the open rows of the hub's Notion Issues database the way an issues sweep walks a GitHub backlog. Each row's observation is verified before it is repaired, fixed in Notion everywhere it reaches, and closed with a reason, a closed date and one closing line; a row that needs the owner's choice stays open with one question and a recommended answer. It fetches through a view, not SQL, because the two share an hourly quota. The database is found through a settings page in the owner's Notion, so a hub can drop its local bridge copy of the skill (#4569).

**Score:** 2

#### Pull Request

dkj-subagents-lifehub: new skill notion-issues-sweep

Plugins: dkj-subagents-lifehub

[PR #4572](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4572)

---

### DEPLOY: feat/4567-concept-developer · 20261129-131008Z

The core team has a new specialist: **Iris 💡, the Concept Developer** (`04-34`). She generates ideas:
a broad set of distinct concepts, angles or options for a question, built with recognised ideation
techniques, then clustered and shortlisted with a rationale and a cheap test for each. Selection stays
with the owner or Priya, and a shortlist goes to Marlowe to be torn down (#4567).

**Score:** 3

#### What makes this deploy extra special

A repo running the core team gets a specialist for brainstorming, where before every specialist worked
toward one conclusion and nobody owned coming up with the options. After updating the plugin, the
roster check reports her as missing from the roster: run `sync-roster` to adopt her, which places an
empty lens and proposes the roster line.

**Score:** 3

#### Pull Request

Iris: a Concept Developer specialist in the core team

Plugins: dkj-subagents-alpha

[PR #4570](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4570)

---

### DEPLOY: feat/4564-dossier-writing-rules · 20261129-125844Z

Inside this repo one lifehub playbook and one lifehub skill gain writing rules.

**Score:** 1

#### What makes this deploy extra special

In a life hub, the placement role now holds four writing rules for every dossier it writes: no em dash in the body, a name of at most two words (a hyphenated word counts as one, a proper name stays whole), data kept once as a table unless a program reads another format, and a page written in splittable sections under its word ceiling. The `dossier-wordcount` skill names the shape of a split: each large section becomes a child dossier, and the parent keeps the summary. A hub can drop the local copy of these rules from its settings page (#4564).

**Score:** 2

#### Pull Request

Ian's manual carries the dossier writing rules

Plugins: dkj-subagents-lifehub

[PR #4568](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4568)

---

### DEPLOY: feat/4562-gate-small-change-lane · 20261129-031023Z

`open-pr` now holds a PR body's `Lane: small-change` line against the diff before the gates run. More
than thirty changed lines, more than three files, a new file, or a path on the lane's exclusion list
(agent defs, personas, manuals, skills, hooks, scripts, any `CLAUDE.md`, plugin content, everything under
`.claude/` and `.github/`, manifests and dependency files, tooling configuration, `.gitignore`,
`CODEOWNERS`, environment files) refuses the PR, and the way past is to drop the line and take the full
chain. The branch document is not counted, and a non-ASCII path is unquoted before it is matched. The
security-relevant exclusion, and the structural ones a path cannot show (schema, locale keys), stay the
reader's judgement
([#4562](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4562)).

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Gate the small-change lane against the diff

Plugins: dkj-repo-workflow, dkj-subagents-alpha

[PR #4565](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4565)

---

### DEPLOY: feat/4559-contact-updates · 20261129-025618Z

Inside this repo one lifehub playbook gains a rule.

**Score:** 1

#### What makes this deploy extra special

In a life hub whose updates store carries contact fields, the placement role now records each contact moment with a person as a dated Update with **one-on-one**, **initiative** and **feeling** filled in (an unstated field left empty, never guessed), instead of rewriting the dossier's summary, so the behavioural analyst can compare contact patterns over time. A hub can drop the local bridge rule it kept for this (#4559).

**Score:** 2

#### Pull Request

lifehub: structured contact Updates in the placement role's manual

Plugins: dkj-subagents-lifehub

[PR #4561](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4561)

---

### DEPLOY: feat/4556-specialist-registry · 20261129-024035Z

Inside this repo one lifehub playbook gains a structural rule.

**Score:** 1

#### What makes this deploy extra special

In a life hub, the placement role now keeps one **specialist registry** table that the sources, mechanisms and analyses relate to, instead of a hard-coded specialist list on each table, and moves any such list it finds onto the relation. Prevents the drift a first live round measured: four lists already at 11, 6, 6 and 5 names (#4556).

**Score:** 2

#### Pull Request

Knowledge tables relate to one specialist registry instead of hard-coded lists

Plugins: dkj-subagents-lifehub

[PR #4560](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4560)

---

### DEPLOY: feat/4553-small-change-lane · 20261129-023157Z

Chris now sizes a chain to the change. A change that passes the small-change test (about thirty lines in
at most three files, nothing new in structure, no shared core, guardrail or security-relevant code, nothing irreversible) takes
the short lane: the builder works inline, with no research, design or reviewer fan-out. The safety floor
stays: the branch, the preview and the owner's look, the PR and its gates, and a hotfix's back-flow. The
PR body names the lane. The test and the reasoning are in Chris's manual
([#4553](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4553)).

**Score:** 3

#### What makes this deploy extra special

A small visible change in a consumer store no longer pays five to fifteen minutes of subagent chain.
The owner notices it on the next small theme fix.

**Score:** 3

#### Pull Request

A small-change lane: a chain sized to the change, keeping only the safety floor (#4553)

Plugins: dkj-subagents-alpha

[PR #4563](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4563)

---

### DEPLOY: feat/4555-analyses-own-home · 20261129-022821Z

Inside this repo two lifehub playbooks gain one rule each.

**Score:** 1

#### What makes this deploy extra special

In a life hub, the behavioural analyst now delivers each conclusion about the person as **one analysis record** with a status (*open*, then *confirmed*, *revised* or *rejected*, with *replaced by*) and a next-question field, and the placement role files it **beside the dossiers, never in the source library**, its full text once: the dossier links to it and the update is a log line. Prevents what a first live round measured: an analysis table created inside the external-knowledge library, and one conclusion written three times (#4555).

**Score:** 2

#### Pull Request

Analyses about the person: their own home, one full text and a lifecycle

Plugins: dkj-subagents-lifehub

[PR #4558](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4558)

---

### DEPLOY: feat/4554-references-read-depth · 20261129-020339Z

Inside this repo the shared `knowledge-lookup` block and two lifehub playbooks gain a field and a floor.

**Score:** 1

#### What makes this deploy extra special

Every specialist carrying the [`knowledge-lookup`](../../plugins/dkj-subagents/subagent-shared/knowledge-lookup.md) block now records each reference row's **read depth** (full text, abstract, summary or not opened), so a later session can find the rows still waiting to be re-opened. The behavioural analyst marks a mechanism *established* only when at least one linked source is graded moderate or high and was read beyond its abstract; otherwise it is *mixed* at best. Prevents the failure measured in a first live round: a mechanism marked *established* on one low-graded narrative review (#4554).

**Score:** 2

#### Pull Request

References rows: read depth field and an evidence floor for established

Plugins: dkj-subagents-alpha, dkj-subagents-developers, dkj-subagents-lifehub

[PR #4557](https://github.com/DKJ-Solutions/dkj-marketplace/pull/4557)

---

