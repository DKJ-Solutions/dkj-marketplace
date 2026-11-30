## fix/4639-vault-write-rule-older-skills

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

Issue #4639: the four older lifehub skills that write vault files from foreign text (`agenda-sync`,
`agenda`, `inbox-sweep`, `ai-radar`) carried only the thin "no `/`, `\` or `..`" guard. Verified on
`main` that the rule they should point at (Ian's manual, #4638) has landed, so the repair is a pointer,
not a copy.

### CREATE

- [x] `agenda-sync`, `agenda` (Agenda file and task card), `inbox-sweep` (step 3) and `ai-radar` (new
  product page) point their vault writes at *A vault write stays in its folder, and foreign text stays
  one value*; the thin guard is gone from all four.
- [x] Ian's manual names the four as writers under the rule, and its target clause names the Agenda and
  product-page folders beside Tasks and Dossiers.

### TEST

- [x] `grep` for the thin guard over the lifehub plugin: no hit left. Doc-only change; the gates run in
  `ship-pr`.

### DEPLOY: fix/4639-vault-write-rule-older-skills

The lifehub skills `agenda-sync`, `agenda`, `inbox-sweep` and `ai-radar` now build a vault file from a
calendar title, a mail or a post under the same confinement and escaping rule as the newer vault skills,
instead of a name check that left drive prefixes, streams and unescaped frontmatter open.

**Score:** 2

#### What makes this deploy extra special

N/A -- the hub's owner sees the same files written; only a hostile title is now kept in one value.

**Score:** N/A

#### Pull Request

Point the older lifehub vault-writing skills at the vault-write rule

