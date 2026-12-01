## feat/4665-asana-mirror-for-marketplace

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

#### Decisions

- Owner, December 1, 2026 (#4665 thread): board `1216936502427971`; only issues concerning BWJ get a card,
  admitted by a `bwj` label with a backstop on the BWJ extension's path; only the Asana half reaches here.
- Owner, this session: the Asana half arrives by enabling `dkj-repo-workflow-bwj` (its store chapters are
  self-scoped and do not reach a repo with no store), with a new seam `Get-AsanaMirrorLabel` so `minor` keeps
  its release-tier meaning here.

### CREATE

- [x] `Get-ProjectMirrorLabel` in `asana-mirror-gate.ps1`: `Get-AsanaMirrorLabel`, else the reach label
- [x] guard-asana-mirror, guard-reach-reason, asana-link-pickupcheck and closed-message-sessioncheck judge it
- [x] closed-message-sessioncheck checks `dkj-marketplace` as it checks phone-factory (closed-message alone)
- [x] report-issue and adopt-dkj-repo-workflow-bwj name the seam; adopt names this repo's one workflow
- [x] `scripts/repo-config.ps1`: workspace, board, stage map, Type and Prio-Score fields, `bwj`, resolves matchers
- [x] `.github/workflows/asana-closed-message.yml` from its template, pinned to v8.0.0
- [x] `.github/workflows/bwj-label-backstop.yml`: a PR changing the BWJ extension labels the issues it closes
- [x] Enable `dkj-repo-workflow-bwj`: settings, root `CLAUDE.md` import, consumer record
- [x] Facts and lenses: `this-repo.md`, `SPECIALISTS.md`, Sylvester's lens
- [x] `bwj` label created on the repo
- [x] Sebastian's review: in a public repo `asana-closed-message.ps1` writes only to a task on `Get-AsanaProjectGid`'s board (a stranger can write the marker); this repo's workflow is pinned to that commit until the next release
- [x] Victor's review: the backstop labels this repo's issues only and comments on the PR what is owed; a throwing config is tested

### TEST

- [x] closed-message-sessioncheck, guard-asana-mirror, guard-reach-reason, asana-link-pickupcheck suites green
- [x] dkj-repo-workflow-bwj: the public-repo verdict and three end-to-end runs (no board, another board, own board)
- [x] script-contract (fixture no longer inherits this repo's Asana answers) and config-blueprint (regenerated) green

### DEPLOY: feat/4665-asana-mirror-for-marketplace

Issues in this repo that concern BWJ now get a card on BWJ's Asana board. They carry the new `bwj`
label and are filed through `report-issue`, because `dkj-repo-workflow-bwj` is enabled here for its
ticket chapter alone. A new `Get-AsanaMirrorLabel` seam lets a repo name the label that earns a card
when that label is not its reach label, so `minor` keeps its release-tier meaning here. Every check
that asks "should this issue be on the board?" now reads that seam. `asana-closed-message` reports a
close on the card, and `bwj-label-backstop` adds `bwj` to the issues a pull request closes when that
pull request changes the BWJ extension, and says on the pull request that the card is still owed. In a
public repo the closed message now writes only to a task on the repo's own board, because anybody can
put a task marker in a public issue. The workflow posts once the `ASANA_PAT` secret is set.

**Score:** 3

#### What makes this deploy extra special

A store that answers nothing sees no change: unanswered, the seam falls back to the reach label, the way
it always worked. A repo whose reach label means something else can now mirror a narrower set of issues. A private store
keeps its cross-board links: the board check applies to a public repo alone.

**Score:** 1

#### Pull Request

Mirror BWJ-relevant marketplace issues to Asana
