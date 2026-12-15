# Changelog

## [Unreleased]

**12 / 16 minor entries** <!-- pending-tally -->

### DEPLOY: docs/5174-log-immutable · 20261215-211431Z

A log in a life hub is now never changed once it lands: a correction or addition is a new log that links
the first in `About`. A solved problem note keeps its original text, and the solution note links it. A
log carries no last-edit time.

**Score:** 3

#### What makes this deploy extra special

A hub owner notices it the first time a session solves a problem: the problem log stays as it was.

**Score:** 3

#### Pull Request

lifehub: a log is immutable once it lands; a correction is a new log

Plugins: dkj-specialists-lifehub

[PR #5179](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5179)

---

### DEPLOY: fix/5185-sweep-decisions-not-now · 20261215-170942Z

`github-issues-sweep-decisions` now records a **Not now** answer on the issue, skips that issue on the next
pass until its thread moves, and on a second Not-now asks what the issue really waits on and re-parks it
under that label, so the owner is no longer asked the same decision on every pass
([`github-issues-sweep-decisions`](../../plugins/dkj-repo-workflow/skills/github-issues-sweep-decisions/SKILL.md), [#5185](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5185)).

**Score:** 3

#### What makes this deploy extra special

An owner who runs the decisions sweep is no longer asked again about an issue they already deferred, and an
issue deferred twice moves to the label it actually waits on.

**Score:** 3

#### Pull Request

github-issues-sweep-decisions records a Not-now and re-parks a repeated one

Plugins: dkj-repo-workflow

[PR #5188](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5188)

---

### DEPLOY: docs/5184-plan-board-multi-home · 20261215-170554Z

A task on an Asana plan board, such as a project's phase plan, now has a documented route when its work
becomes an issue: a person adds it to the home board as well, and the session files the issue through
`report-issue`, so the link line, the `created:` comment and the closed message reach it
([#5184](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5184)).

**Score:** 2

#### What makes this deploy extra special

Whoever follows a plan-board task in Asana now sees its GitHub issue and its close on that task, once it
is also added to the BUILD board.

**Score:** 2

#### Pull Request

A plan-board task that becomes development work is multi-homed on the BUILD board

Plugins: dkj-repo-workflow-bwj

[PR #5187](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5187)

---

### DEPLOY: fix/5176-uncarded-bwj-close-guard · 20261215-163928Z

`ship-pr` and `open-pr` now refuse to close an issue that belongs on the Asana board while it has no card
yet, so the card is made before the merge instead of the next session opening on a session-check error.
In this repo a change to the BWJ extension counts as belonging on the board, because the backstop labels
those issues only after the PR opens
([#5176](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5176)).

**Score:** 2

#### What makes this deploy extra special

Whoever runs `dkj-repo-workflow-bwj` is stopped at the ship, with the way through, when an issue on the
board's label has no card yet; the card no longer arrives after the work is done.

**Score:** 2

#### Pull Request

A ship that closes a bwj issue with no Asana card is refused before the merge

Plugins: dkj-repo-workflow-bwj

[PR #5183](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5183)

---

### DEPLOY: fix/5181-intake-resolved-review · 20261215-162517Z

An intake that finds a ticket already resolved now moves its Asana card to the review section instead of
leaving it untouched, and it reads the task's subtasks, so a parent is never judged done while a subtask
under it is still open ([`asana-intake`](../../plugins/dkj-repo-workflow/extensions/dkj-repo-workflow-bwj/skills/asana-intake/SKILL.md), #5181).

**Score:** 3

#### What makes this deploy extra special

A colleague's resolved ticket now shows up in the review section on the board, and an open subtask is no
longer skipped. They see it the next time an intake finds work already done.

**Score:** 3

#### Pull Request

asana-intake: an Already resolved ticket moves to review, and subtasks are read

Plugins: dkj-repo-workflow-bwj

[PR #5182](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5182)

---

### DEPLOY: fix/5177-born-after-close-comment · 20261215-160928Z

A card that `report-issue` creates after its GitHub issue was already closed now gets the same
closed line every other closed card gets, in the `InReview` section, instead of a comment each session
worded on its own. One of those improvised comments said "is done:", a form no workflow posts
([#5177](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5177)).

**Score:** 1

#### What makes this deploy extra special

Colleagues reading a BWJ Asana board no longer meet a comment wording they do not recognise on a
late-created card.

**Score:** 1

#### Pull Request

A card created after its issue closed gets the fixed closed message

Plugins: dkj-repo-workflow-bwj

[PR #5180](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5180)

---

### DEPLOY: feat/5175-log-heading · 20261215-160200Z

Lifehub notes now get one heading above their log trail: `## Log`, in a dossier, a story and a hub issue
alike, linked from a table of contents as `[[#Log|Log]]`. Every specialist and skill that writes a trail
line writes it under `## Log`; the dossier audit reads `## Log` and still accepts the older `## Logbook`
and `## Bewerkingsgeschiedenis`, so an existing hub needs no migration to keep working.

A lifehub user notices it the first time a log is written and its trail line lands under the new heading.

**Score:** 3

#### What makes this deploy extra special

Nothing beyond the rename: an existing hub keeps working without a migration, so the user has nothing to act on.

**Score:** N/A

#### Pull Request

lifehub: the heading above a note's log trail is ## Log everywhere

Plugins: dkj-specialists-lifehub

[PR #5178](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5178)

---

### DEPLOY: feat/5172-asana-subtask-hooks · 20261215-153407Z

A session that lists Asana tasks with `get_tasks` is now told that the listing shows no subtasks, and
one that completes a task is asked first whether every subtask is done. The new hook
`asana-subtask-context` in `dkj-repo-workflow-bwj` adds that context and never blocks. It answers a
measured case in which a session built from a parent's notes alone and closed two parents with five
subtasks still open
([#5172](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5172)).

**Score:** 2

#### What makes this deploy extra special

Whoever runs `dkj-repo-workflow-bwj` sees the subtask reminder in their sessions after the next plugin
update, at the two moments a task's subtasks were measured being missed. Nothing to configure, and it
never stops a call.

**Score:** 2

#### Pull Request

Asana subtask hooks: read a task's subtasks before scoping or completing it

Plugins: dkj-repo-workflow-bwj

[PR #5173](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5173)

---

### DEPLOY: feat/5162-robot-machine · 20261215-152227Z

This repo's developers gain a tested, mirrored check script and a skill page; nothing existing changes.

**Score:** 2

#### What makes this deploy extra special

**There is now a check for the robot machine.** Which PC becomes the central Claude Code robot is still open, so the requirements are written as a list any machine can be checked against in one run. The new `robot-machine` skill names six of them: a Console API key (`ANTHROPIC_API_KEY`), Claude Code, a signed-in `gh`, a git identity, the `dkj-marketplace` clone, and no sleep on AC power. `check-robot-machine.ps1` reports a verdict per requirement and never prints the key. The page also says why the robot runs on an API key and never on one person's subscription: Anthropic's terms allow a key used by a company's own people, and rule out a personal plan acting for others.

**Score:** 3

#### Pull Request

robot-machine skill: requirements and a check for a central Claude Code robot PC

Plugins: dkj-repo-workflow

[PR #5166](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5166)

---

### DEPLOY: feat/5167-subjects-form-field · 20261215-144144Z

**A life hub's subject notes now record their form, `Wiki` or `Thesis`** ([#5167](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5167)).
Ian sets the form field whenever he writes a subject note (`Wiki` for the encyclopedia layout,
`Thesis` for a full research report, which does carry sources), and Auden's manual names the thesis
structure (*About this report*, *Summary*, *Foreword*, numbered chapters, *Bibliography*,
*Appendices*) so his report matches `Form: Thesis`. The note's kind cannot stand in for it: in one
hub only 4 of 27 research notes were theses. A hub that carried the rule in its own schema can drop
that bridge once it takes this release.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the entry above.

**Score:** N/A

#### Pull Request

lifehub: Subjects notes carry a Form field (Wiki or Thesis)

Plugins: dkj-specialists-alpha, dkj-specialists-lifehub

[PR #5170](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5170)

---

### DEPLOY: feat/5161-owner-word-takeover · 20261215-143528Z

An owner who names an issue can now claim it when a branch for it, written by another account, sits on
origin with no claim marker: `claim-issue.ps1 <n> -Tag -TakeOver -OwnerWord "<who, when>"` resumes it
and records the word in the handover comment. If a pull request is open on that branch, the claim goes
through but the work continues on a new branch. A sweep never passes it on its own choice. The plain
claim's refusal no longer says somebody is working the issue when no claim stands (#5161).

**Score:** 3

#### What makes this deploy extra special

An owner's "take this issue" no longer stalls on a co-owner's or a second account's leftover branch
until its PR merges.

**Score:** 2

#### Pull Request

claim-issue: let an owner who names an issue take over a marker-less branch another account wrote

Plugins: dkj-repo-workflow

[PR #5168](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5168)

---

### DEPLOY: feat/5163-decision-ruling-line · 20261215-141127Z

A session that takes a reversible choice itself now reports it in one fixed line, `Chose: <what> -- <why> -- <cost if wrong>` (`Gekozen: ...` in Dutch), described beside the **Decisions** field of the working profile and in Chris's manual. `measure-decision-stops` counts those lines next to the `AskUserQuestion` stops and prints taken vs. asked, so whether a decision dial pays off (#4005) can be reopened on data. Which choices a session may take is unchanged.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Decisions: a fixed line for a reversible choice a session takes itself

Plugins: dkj-repo-workflow, dkj-specialists-alpha

[PR #5165](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5165)

---

### DEPLOY: feat/5155-auto-repair-tail-fold-and-contract · 20261215-134326Z

Four more session-check errors no longer wait on the person. They now end in `(auto-repair)`, so per the constitution's rule (#5138) the session repairs them in its first turn: an unfolded changelog entry on the trunk (`unfolded-entry-sessioncheck`, which runs the fold), and three `script-contract-sessioncheck` errors (the workflow folder under its old name, a branch-prefix table that differs from the shared one, and a `Get-TriageLabels` that lags behind the canonical set), each repaired by an existing adopt step or a blueprint record. Errors whose repair needs a judgement keep no tail (#5155, second step).

**Score:** 3

#### What makes this deploy extra special

A skipped fold or a stale seam lib used to sit at session start until the person read it and acted on it. Now the session carries out the repair itself, before the first assignment.

**Score:** 2

#### Pull Request

Auto-repair tail on the fold and script-contract errors (#5155 step 2)

Plugins: dkj-repo-workflow

[PR #5164](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5164)

---

### DEPLOY: fix/5158-inbox-research-to-dossier · 20261215-132237Z

Inbound #5158 from a consumer hub: an inbox thread asking for research about a repository was filed as an issue there and had to be moved into a dossier by hand.

**Score:** 2

#### What makes this deploy extra special

A life hub's inbox sweep now files a note asking for research, a comparison or advice about a repository as a research dossier in the hub, and keeps issues for threads that ask for a change (#5158).

**Score:** 3

#### Pull Request

inbox-sweep: research about a repo is a hub dossier, not an issue

Plugins: dkj-specialists-lifehub

[PR #5160](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5160)

---

### DEPLOY: feat/5155-auto-repair-tail-session-checks · 20261215-131205Z

A plugin that is behind no longer reads as something the person must handle: `consumer-sessioncheck`'s
"behind" errors, on both the consumer path (`plugin-versions -Brief`) and the source-repo path
(`check-consumers`), now end in `(auto-repair)` and name the `update-plugins` skill. Per the
constitution's rule on session-check errors (#5138), the session runs that update in its first turn
unasked, and the session-start summary counts these errors as Claude's to repair (#5155, first step).

**Score:** 3

#### What makes this deploy extra special

The most common session-start error, a plugin one release behind, is now repaired by the session instead of waiting on the person to read it and act.

**Score:** 3

#### Pull Request

Session checks: auto-repair tail on mechanically repairable errors

Plugins: dkj-repo-workflow

[PR #5159](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5159)

---

### DEPLOY: fix/5154-inbox-sweep-future-event-date · 20261215-125928Z

[`inbox-sweep`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sweep/SKILL.md) no
longer dates a Logbook Update at the appointment a mail announces: the Update carries the mail's time,
the announced date goes in the Agenda row and the text, and
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says an Update's event datetime is never later than its received property (#5154).

A future-dated Logbook note sat at the top of the Log table, filed in next year's folder, above
everything that had actually happened. A life-hub owner sees the log stay in real order.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: it changes one dating rule in one skill and its manual line.

**Score:** N/A

#### Pull Request

inbox-sweep: a Logbook note's Event date is never a future announced date

Plugins: dkj-specialists-lifehub

[PR #5156](https://github.com/DKJ-Solutions/dkj-marketplace/pull/5156)

---

