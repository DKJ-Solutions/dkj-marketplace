## feat/4808-hub-sweep-awaiting-labels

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

Inbound #4808 (with its widening comment): the hub's Issues get two parking labels under the GitHub
names, `awaiting-release-external` and `awaiting-decision-dev`, read from the sweep's settings. The
sweep skips a release-waiting issue until the inbound it cites has landed in the installed plugin, and
the question/decision pair sets and clears the decision label.

### CREATE

- [x] `obsidian-issues-sweep`: step 0 names the optional labels property and the two label names;
  step 2 skips a release-waiting issue and lifts the label once the cited inbound is closed as
  completed and its number appears in the installed plugin's files; step 4 adds the decision label
  with the question; the report names the new skip.
- [x] `obsidian-issues-sweep-decisions`: step 3 takes the decision label off with the decision line.
- [x] Filed #4809: `inbox-sweep` still names the retired `awaiting-decision`.

### TEST

- [x] Doc-only change; the gates `ship-pr` runs (integrity, script contract, suites) judge it.

### DEPLOY: feat/4808-hub-sweep-awaiting-labels

`obsidian-issues-sweep` now parks a hub issue labelled *waiting on a release*
(`awaiting-release-external` by default) until the inbound it cites as `owner/repo#n` is closed as
completed and named in the installed plugin, then lifts the label and works it in the same sweep. An
owner's question now also carries *waiting on the owner's choice* (`awaiting-decision-dev`), which
`obsidian-issues-sweep-decisions` takes off with the decision line. Both names come from the hub's
settings; a hub without a labels property is unchanged
([#4808](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4808)).

**Score:** 3

#### What makes this deploy extra special

A lifehub owner no longer re-checks release-waiting issues by hand each sweep, and sees at a glance
which issues wait on their answer, once their hub's settings name a labels property.

**Score:** 3

#### Pull Request

The hub issues sweep parks an issue waiting on a release, and labels an owner's question
