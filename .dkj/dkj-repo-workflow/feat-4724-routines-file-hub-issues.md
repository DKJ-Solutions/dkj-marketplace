## feat/4724-routines-file-hub-issues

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

Verified on pickup: `grep -il issues skills/*/SKILL.md` in `dkj-specialists-lifehub` matches only the
issues-sweep skills; the #4566 rule lives in the subagents' shared block, which an unattended routine
(a skill run in the main loop) never loads. One shared page beside `settings-lookup.md` and
`vault-schema.md`, linked from each routine, rather than five copies.

### CREATE

- [x] `skills/agenda-sync/hub-findings.md`: the filing rule for unattended runs, the "cannot run at all"
  case deduplicated on an open issue, and pointers to `obsidian-issues-sweep` and `vault-schema.md` for
  the mechanics
- [x] `agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`, `ai-radar`: the hard limits allow
  the Issues-store write and link the page; the report names every issue filed or updated

### TEST

- [x] Diff read: every routine links the page with the right relative path, and no write limit
  loosens beyond the Issues store (still no git, no delete)
- [x] The gates run in `ship-pr`

### DEPLOY: feat/4724-routines-file-hub-issues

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

