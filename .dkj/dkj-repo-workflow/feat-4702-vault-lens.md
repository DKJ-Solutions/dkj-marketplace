## feat/4702-vault-lens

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

Optional specialist-<id>-vault-lens.md: roster check, sync-roster, shared block, README, tests.

### CREATE

- [x] `check-report-lib.ps1` (and its three byte-identical mirrors): a `VaultLens` kind in `Get-SpecialistFileShapes` (`specialist-<g>-<id>-vault-lens.md`), and `Get-SpecialistFiles -Kind Lens` no longer returns a vault lens its `*-lens.md` filter matches.
- [x] `check-roster-sync.ps1` (and its mirror): a vault lens is a known kind in `Get-UnknownLensNameById`, so never a `[LENS-NAMING]` trace standing in for a missing repo lens; `Get-LensIds -Kind VaultLens` feeds the orphan scan, so one whose specialist is gone is reported as `orphan '<id>' (vault lens)`. `sync-roster` acts only on this check's findings, so it leaves vault lenses alone with no change of its own.
- [x] `specialist-shared/lens-optional.md`: a second bullet -- a vault lens is optional and read only in a turn that works in the vault; agent defs rebuilt with `build-agent-defs.ps1`.
- [x] `plugins/dkj-specialists/README.md`: the vault lens under "The manual: portable craft + repo lens" and a row in the lens/references table; the stale `<group>-<id>-extension.md` lens path there corrected to `specialist-<group>-<id>-lens.md`.

### TEST

- [x] `roster-sync.tests.ps1` case 4b: optional (in sync with and without one), never the repo lens, never a `[LENS-NAMING]` trace, an unbacked one is an orphan. 433 pass; with the guard removed the two vault asserts and the mirror assert fail.

### DEPLOY: feat/4702-vault-lens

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

