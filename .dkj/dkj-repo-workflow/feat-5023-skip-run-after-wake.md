## feat/5023-skip-run-after-wake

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

Resolves #5023 (feature-inbound). The plugin had no shared "who runs today" step, so the wake check
becomes a shared page beside `hub-findings.md`, linked from every unattended lifehub routine.

### CREATE

- [x] New shared page `skills/agenda-sync/fresh-wake.md`: the check (later of last boot and last wake,
  15 minutes), first step of a scheduled run only, a skip writes nothing, an unreadable check goes on.
- [x] One bullet linking it in `agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier` (hard
  limits) and `ai-radar` (beside its hub-findings link); `hub-findings.md` Boundaries points to it.

### TEST

- [x] Diff read: every new relative link resolves (`fresh-wake.md` in agenda-sync,
  `../agenda-sync/fresh-wake.md` elsewhere); no personal name, path or em dash in the new text. The
  link and integrity checks run in `ship-pr`'s gate.

### DEPLOY: feat/5023-skip-run-after-wake

A life hub's scheduled routines (`agenda-sync`, `inbox-sync`, `task-phases`, `tasks-to-dossier`,
`ai-radar`) now skip their turn when the computer booted or woke less than 15 minutes ago, writing
nothing, so a run can no longer act on a vault the sync service has not brought up to date
([`fresh-wake.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/fresh-wake.md),
[#5023](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5023)).

**Score:** 3

#### What makes this deploy extra special

A hub owner with more than one computer stops getting duplicate cards and merged state pages after a
machine wakes from a long sleep; a hub on one computer sees its first run after a wake move to the next
turn.

**Score:** 3

#### Pull Request

dkj-specialists-lifehub: a scheduled hub run skips its turn when the computer woke less than 15 minutes ago

