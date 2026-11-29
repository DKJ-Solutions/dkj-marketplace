## feat/4567-concept-developer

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

#4567: the owner approved the field (November 29, 2026) and then the person: **Iris** 💡, id `04-34`,
group 04 beside Gwen #12 and Uma #32. A concept developer, deliberately not a facilitator: she delivers
a set of ideas to choose from rather than running a question session. Built in the shape of #3974's
branch (Uma).

### CREATE

- [x] Agent def `specialist-04-34-subagent.md` (Read/Write/Edit for the idea set, WebSearch/WebFetch
  for inspiration from other fields, with the web-content and no-Artifact shared blocks), filled by
  `build-agent-defs.ps1`, registered in the core team's `plugin.json` and its description.
- [x] Manual `specialist-04-34-manual.md`: divergence before convergence, recognised techniques, the
  shortlist as a proposal, the boundaries against Priya, Marlowe, Rebecca, Gwen, Uma and Auden, hard
  rules (no copying, borrowing named), a "what finished looks like" list, tone.
- [x] This repo adopts her: empty `VUL-IN` lens, roster line in `SPECIALISTS.md`, the
  `consumers/dkj-marketplace.json` extensions array, the README's team list.
- [x] Marlowe's manual names the generate / tear-down boundary from his side.
- [x] `SPECIALISTS.md` no longer lists Uma among the specialists with an empty lens: hers has held
  this repo's wireframe context since #4002. Iris takes that place.

### TEST

- [x] `build-agent-defs.ps1`: the new def's shared blocks filled, every other def already in sync.
- [x] Four gates locally: 0 errors. The roster check reports `04-34` as an info-level orphan, because
  this session runs the installed v7.7.0 copy, which does not ship her yet.

### DEPLOY: feat/4567-concept-developer

The core team has a new specialist: **Iris 💡, the Concept Developer** (`04-34`). She generates ideas:
a broad set of distinct concepts, angles or options for a question, built with recognised ideation
techniques, then clustered and shortlisted with a rationale and a cheap test for each. Selection stays
with the owner or Priya, and a shortlist goes to Marlowe to be torn down (#4567).

**Score:** 3

#### What makes this deploy extra special

A repo running the core team gets a specialist for brainstorming, where before every specialist worked
toward one conclusion and nobody owned coming up with the options. After updating the plugin, the
roster check reports her as missing from the roster: run `sync-roster` to adopt her, which places an
empty lens and proposes the roster line.

**Score:** 3

#### Pull Request

Iris: a Concept Developer specialist in the core team
