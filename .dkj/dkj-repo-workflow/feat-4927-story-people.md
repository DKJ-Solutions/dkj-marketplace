## feat/4927-story-people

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

Issue #4927: a story page gets a `People` property listing the people who take part in it, kept
apart from the strong and weak links. Ian's manual places the field, Onyx's keeps a person out of
the links.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`, story naming rules): People after Tension and
      Fulfilled, never also in the links, inherited by chapters, and every People page embeds a
      `Stories` view filtered on `People` containing `this.file`.
- [x] Onyx's manual (`specialist-04-04-manual.md`): he moves a person out of the strong or weak links
      into People, so a person is never listed twice; chapters carry none.

### TEST

- [x] Docs only; `ship-pr`'s gate runs the integrity checks and suites. No skill or template in the
      plugin lists story properties, so no other file changes. The optional vault-check warning is
      left out.

### DEPLOY: feat/4927-story-people

Lifehub: a story page now carries a `People` property listing the people who take part in it. A person there is no longer also in the strong or weak links, a chapter inherits its book's People, and every People page embeds a view of the stories that person appears in.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner can see at a glance who takes part in a story, and a person's page lists every story they are in.

**Score:** 2

#### Pull Request

A story carries the people in it as a People property

