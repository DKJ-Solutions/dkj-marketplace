## feat/4966-logbook-problem-hook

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

Inbound #4966: carry the consumer's bridge (a `type: prompt` Stop hook in its own settings) as a generic hook shipped by `dkj-specialists-lifehub`, plus the rule in Ian's manual. The related "Time is never empty" decision in the issue's comment contradicts #4962/PR #4965 and is filed apart as #4967 (parked on #4965), so `Time` semantics are untouched here.

The owner's later comments on #4966 are taken where they shape the pair itself (the hub-issue route) and split off where they are their own subject: HH:MM:SS → #4974, every hub-issue opener/closer writes a Logbook note → #4975, the dossier's Logbook property → #4969 (held by another session, commented there).

### CREATE

- [x] `dkj-specialists-lifehub/hooks/hooks.json`: the plugin's first hook, a Stop prompt hook, generic and English (no owner name, vault path or Dutch values: the log folder comes from the hub's settings, the Type values from the Logbook schema). Keeps `$ARGUMENTS`, the `stop_hook_active` escape and the code/test-bug exclusion; timeout 30. Auto-discovered like the developers plugin's, so no manifest key.
- [x] `plugin.json` description and the plugins table in `plugins/dkj-specialists/README.md` name the hook. No version bump.
- [x] Ian's manual (`specialist-04-03-manual.md`): the problem/solution Logbook pair rule under the hard rules, clear of the lines PR #4965 rewrites.
- [x] Hook prompt and Ian's rule carry the hub-issue route: a problem with the notes app or vault is filed in the Issues store first, the problem note gains an `Issue` link, the solution note carries the same `Issue` property (pointing at the same issue note) and it is closed, neither carries a `Dossier`, and every Logbook note names its subject in a relation field, never a body link alone (the issue's last comment, 2026-12-09, taken after a merge of `main`). The hook's explicit `HH:MM` gives way to "the formats the Logbook's rules give", so it cannot contradict #4974 when that lands.
- [x] Every walker of `hooks.json` read for a prompt entry with no `command`: `hook-stdin-guard` already skips it, the dashboard only counts entries, the rest read named manifests. No fix needed.

### TEST

- [x] `hook-stdin-guard.tests.ps1` pins the lifehub manifest's shape: one Stop entry of type prompt with no command, its prompt reading `$ARGUMENTS` and `stop_hook_active`.
- [x] The full gate runs in `ship-pr`.

### DEPLOY: feat/4966-logbook-problem-hook

A new kind of hook in this tree: the first `type: prompt` entry, which every hooks.json walker already tolerated, now pinned in `hook-stdin-guard.tests.ps1` (#4966).

**Score:** 2

#### What makes this deploy extra special

A life hub that enables `dkj-specialists-lifehub` gets a Stop hook: when a session's reply states a problem that affects the owner, or reports one solved, and names no Logbook note for it, a small-model check sends the session back to write the note first. A problem note and its solution note are linked to each other, and Ian's manual carries the rule. A problem with the notes app or the vault itself is filed as a hub issue first, and both notes hang on that issue instead of a dossier. Each turn pays one small-model check. A hub that carried its own copy of this hook as a bridge drops it once it takes this version (#4966).

**Score:** 3

#### Pull Request

lifehub: log a found problem and its solution as a Logbook pair (Stop prompt hook)

