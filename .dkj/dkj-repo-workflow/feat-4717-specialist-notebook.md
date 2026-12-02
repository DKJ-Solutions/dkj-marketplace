## feat/4717-specialist-notebook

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

#### The decision

The issue's third condition keeps the accepted hash in git, and every git write goes through a branch + PR
or one of the constitution's bounded trunk exceptions, so as filed, accepting a notebook would cost the PR
cycle the notebook exists to avoid. The owner chose a **fourth bounded trunk exception** (December 2, 2026):
the notebook acceptance commit, touching the accepted-hash file alone.

#### The shape

- **Three layers**: the live notebook in the vault folder `Get-SpecialistNotebookDir` names; the accepted
  hashes in `.dkj/dkj-specialists/notebooks-accepted.json` (git); the accepted copy in
  `.dkj/dkj-specialists/notebooks/<group>-<id>.md`, a self-ignoring folder, the only file a specialist reads.
- **The folder is named in `scripts/repo-config.ps1`** (a `decide` seam, so the consumer chooses it); a
  subagent learns of its notebook from the shared `lens-optional` block every agent def carries.
- **Migration**: a settled rule moves into the repo lens through the technical writer's branch + PR, and the
  owner removes it from the notebook and accepts the removal.

### CREATE

- [x] `scripts/lib/notebook-lib.ps1`: the seam read, the file discovery, the content rules, hashes, states.
- [x] `scripts/task/accept-notebook.ps1`: read-only by default, `-Apply` commits with git plumbing on
  `origin/<trunk>` and pushes without force, `-Sync` refreshes the copies. Mirrored and registered.
- [x] `plugins/dkj-repo-workflow/hooks/notebook-sessioncheck.ps1`: read-only, shows every change before it counts.
- [x] The `accept-notebook` skill, the `Get-SpecialistNotebookDir` contract entry, this repo's answer (none).
- [x] The `lens-optional` shared block, regenerated into all 30 subagent defs.
- [x] The constitution's four exceptions, the contributing section, this repo's facts, the guard lib's note
  on why `accept:` stays off the typed-commit list.

### TEST

- [x] `scripts/tests/accept-notebook.tests.ps1`, 45 asserts: the content rules, the states and copy actions,
  and a real bare origin with two clones (two machines): accept, push, copy, sync, edit, refusal, withdrawal,
  a planted copy, no seam. Green.
- [x] Code review (Victor), security review (Sebastian), copy edit (Edith), all applied: withdrawal only with
  `-Id` and folder problems block `-Apply` (a half-synced vault must not read as a removal), a lone CR splits
  lines, copies written atomically and never through a link, a reparse-point copy reads as not accepted,
  refused text is not echoed into the session, ASCII-only ids, and every portable "three exceptions" reworded.
  The one open question, a technical owner gate on `-Apply`, is #4719.

### DEPLOY: feat/4717-specialist-notebook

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
