## feat/4638-lifehub-vault-task-skills

> **How this file is read.** A step is `- [ ]` until it is resolved -- `- [x]` done, or
> `- [~]` dropped with the reason, which exists so nobody ticks a box for work they did not do.
> open-pr and ship-pr both refuse while one is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY are the whole top
> level. A section needing its own heading goes in as a `####` UNDER whichever of the four owns
> it. No gate in YOUR repo reads a heading, so this half is on you -- only the repo that authors
> this workflow refuses a fifth (Dave, August 26, 2026).
>
> **AND NOTHING BRANCH-SPECIFIC ABOVE THE FIRST OF THOSE FOUR HEADINGS** -- everything between the
> title and it is this guidance, which is identical in every branch document. A status line, a note about
> THIS branch or an instruction to a session belongs under one of the four, normally as a `####`
> in PLAN. THIS half open-pr refuses, in every repo, before the push -- it reads the shape, so a
> guidance block in your own language passes and your own paragraph here does not (Dave,
> August 26, 2026; refused since #1650).
>
> **DEPLOY takes no steps of its own, and it is WRITTEN LAST** -- it is what the branch DID, once
> TEST says so. Written while steps above it are still open it states an INTENTION, and no gate
> holds it against what landed: the step gate splits this file at that heading and counts only
> above it. The PR title is the one exception -- new-branch -Title writes it at creation, because
> open-pr composes the PR title from it. It is the one part of this file that travels verbatim
> into `CHANGELOG.md` at the merge. In each tier, write the reason
> ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only
> inside this repo belongs under the first `**Score:**`. If the change reaches that reader
> not at all, N/A is a complete answer and the common one. **One hop and no further:** where that
> reader is itself a business, ITS own customers sit one hop past this repo and are never the reader
> here -- they take nothing this repo ships. Name the party that runs the upgrade, and score
> against them.
>
> The phase arc, the marks and the whole form: `DEVELOPMENT-portable.md`, which ships
> with this workflow.

### PLAN

Resolves #4638 (feature-inbound). A consumer runs three daily jobs (task phases, finished tasks into
their dossier, mail into task cards) from personal settings files because the plugin has no skill for
them. Three skills in `dkj-subagents-lifehub` beside `agenda-sync`, reading their settings through
`settings-lookup.md` and working on a vault or Notion. The skills are named in English
(`task-phases`, `tasks-to-dossier`, `inbox-sync`) rather than the issue's Dutch `agenda-taken` and
`taken-naar-dossier`, because every other skill identifier in the plugin is English. The one-way vault
relation the issue flags becomes a single rule in Ian's manual that both card-writing skills link to.

### CREATE

- [x] `task-phases` (Astrid): the eight-phase timeline from the deadline, only ever forward, overdue cards named first, and the yearly copy, listed on its dossier in a vault.
- [x] `tasks-to-dossier` (Ian): the completion date from `last_edited_time` or the vault file's modification time, a log line at the top of the dossier's heading, the processed box, and the recount.
- [x] `inbox-sync` (Astrid): one card per Gmail thread that asks for action, deduplicated on the thread id as Mail ID, with Gmail read-only.
- [x] Ian's manual: *In a vault, a relation is written on both sides*; `inbox-sync` added to the card-writer lists.
- [x] `inbox-sweep` recognises an `inbox-sync` card by its Mail ID; `settings-lookup.md` lists the three new skills.

### TEST

- [x] Documentation-only change to skill pages and a manual; the gates in `ship-pr` (plugin integrity, suites) prove its shape. No script changed.
- [x] Copy edit (Edith) and security review (Sebastian) on the diff; findings applied.

### DEPLOY: feat/4638-lifehub-vault-task-skills

Three new lifehub skills run the daily task jobs on a markdown vault as well as on Notion:
[`task-phases`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/task-phases/SKILL.md) moves
open cards forward along the Fase timeline and copies a finished yearly card to next year,
[`tasks-to-dossier`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/tasks-to-dossier/SKILL.md)
dates a finished card and logs it in its dossier, and
[`inbox-sync`](../../plugins/dkj-subagents/dkj-subagents-lifehub/skills/inbox-sync/SKILL.md) makes one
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

