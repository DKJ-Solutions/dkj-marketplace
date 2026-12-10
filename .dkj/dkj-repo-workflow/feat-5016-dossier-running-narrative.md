## feat/5016-dossier-running-narrative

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

Inbound #5016: a consumer hub's owner asked that the dossier body follow the timeline. Add the rule to
Ian's manual (specialist 04-03), in the Logbook section beside the Summary rule (#4867) and the trail
line (#5006). Doc-only, so the small-change lane: no research or reviewer fan-out.

### CREATE

- [x] Added *And the dossier body's narrative is rewritten as a running story* to the Logbook section of
  `plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md`, right after the
  Summary rule: prose retold to the current state, each event linking its Update, lasting facts and the
  Summary untouched, recount with `dossier-wordcount`.

### TEST

- [x] Doc-only change; the plugin-integrity gate and the suites run in `ship-pr`.

### DEPLOY: feat/5016-dossier-running-narrative

Ian's manual (lifehub team, specialist 04-03) now asks that after a Logbook Update the dossier body's
narrative section is rewritten as a running story: how it started, what changed and why, where it
stands now, with each event linking the Update it comes from. The Summary stays the back cover (#4867)
and lasting facts keep their own sections; the page is recounted with `dossier-wordcount` afterwards.

**Score:** 2

#### What makes this deploy extra special

A hub owner who writes Updates sees their dossier pages read as a story that keeps pace with the
timeline, instead of a static description with a list underneath. The consumer's local bridge in its
`Logbook/_rules.md` can go once this release lands.

**Score:** 3

#### Pull Request

Ian's manual: after an Update, rewrite the dossier body as a running narrative

