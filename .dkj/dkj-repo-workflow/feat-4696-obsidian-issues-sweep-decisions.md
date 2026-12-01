## feat/4696-obsidian-issues-sweep-decisions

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

#4696: `obsidian-issues-sweep` leaves an issue open with one owner's question when the repair needs the
owner (step 4), and nothing walks those questions. Measured in a consumer: 12 of 12 open hub issues
waited on one. A sibling skill, modelled on `github-issues-sweep-decisions`, puts them to the owner as
menus and records each answer on the issue; the next sweep carries it out. Name per #4697.

### CREATE

- [x] New skill `obsidian-issues-sweep-decisions` (lifehub): reads the sweep's settings, lists the open
  questions without a decision line, asks four per menu with *Not now* and *Drop it*, records a dated
  decision line below each question, closes only on *Drop it*.
- [x] `obsidian-issues-sweep`: an optional question marker in its settings, and step 4 reads a decision
  line below the question as the owner's answer.
- [x] `settings-lookup.md` names the new skill and whose settings it reads.

### TEST

- [x] Prose-only skill change; copy edit and security review on the diff, the integrity gate and the
  suites run in `ship-pr`.

### DEPLOY: feat/4696-obsidian-issues-sweep-decisions

New in the life hub: `/dkj-specialists-lifehub:obsidian-issues-sweep-decisions` walks the hub's open
issues that wait on an owner's question in one pass, as menus of four, and writes each answer on the
issue as a dated decision line, which the next `obsidian-issues-sweep` carries out
([`SKILL.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/obsidian-issues-sweep-decisions/SKILL.md),
[#4696](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4696)).

**Score:** 3

#### What makes this deploy extra special

A life-hub owner whose sweep ends with every issue waiting on a question can now answer them all in one
sitting instead of opening each issue, and the next sweep acts on the answers.

**Score:** 3

#### Pull Request

Add obsidian-issues-sweep-decisions
