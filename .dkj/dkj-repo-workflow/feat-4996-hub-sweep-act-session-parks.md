## feat/4996-hub-sweep-act-session-parks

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

Inbound #4996: the hub sweep knew two parking labels (#4808); a hub issue can also wait on the owner's
act or on a dedicated session. Add both as optional settings, skip them in step 2, set the act label in
step 4 where a decided next step is the owner's, and name both in the report.

### CREATE

- [x] `obsidian-issues-sweep/SKILL.md`: two optional label settings (step 0), the skip and who takes
  the labels off (step 2), the act label set with the status line (step 4), two report forms (step 5).

### TEST

- [x] Docs-only change to one skill page; no script reads these labels. `ship-pr`'s gate runs the
  integrity checks.

### DEPLOY: feat/4996-hub-sweep-act-session-parks

`obsidian-issues-sweep` now knows two more parking labels for a hub issue: *waiting on the owner's act*
(`awaiting-action-dev` by default) and *waiting on a dedicated session* (`awaiting-session-dev`). The
sweep skips an issue carrying either and lists it once in the report; it sets the act label itself when
it leaves a decided issue open because the next step is the owner's, and never takes either label off.
Both names come from the hub's settings; a hub without a labels property is unchanged
([#4996](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4996)).

**Score:** 2

#### What makes this deploy extra special

A lifehub owner whose hub issues wait on their own act or on a session with them sees that as a label,
as on GitHub, instead of a dated status line the sweep cannot read back.

**Score:** 2

#### Pull Request

obsidian-issues-sweep parks a hub issue under awaiting-action-dev and awaiting-session-dev too

