## docs/4937-profile-plugin-prereq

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

Inbound #4937: the claude.ai preference line that loads `dkj-specialists-alpha:orchestrator` names no
prerequisite and no fallback. Verified: `working-profile.md` item 1 named only the skill, and
`SKILL.md` has no word on the skill being absent (it cannot: an absent skill is never read). So the
fallback goes into the preference line the page recommends, which is the one text such a session loads.

### CREATE

- [x] `working-profile.md`, item 1 under "In a claude.ai or desktop chat": the prerequisite (the plugin
  enabled on the account), the December 7 measurement, and a fallback sentence for the preference line
  itself (read-only attach of the public repo, read and adopt the persona, say subagents are absent).
- [x] Copy edit (Edith #17) and security look (Sebastian #23) on the diff; findings applied.

### TEST

- [x] Doc-only change; the gates run through `ship-pr`.

### DEPLOY: docs/4937-profile-plugin-prereq

The working-profile page now says that the claude.ai preference line loading Chris works only once
`dkj-specialists-alpha` is enabled on that account, and gives a fallback sentence to put in the line
itself: attach `DKJ-Solutions/dkj-marketplace` read-only, read and adopt Chris's persona, and say the
specialists are not callable as subagents
([#4937](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4937)).

**Score:** 2

#### What makes this deploy extra special

A chat user whose account lacks the plugin gets a working Chris instead of a preference line naming a
skill that does not exist.

**Score:** 2

#### Pull Request

Working profile: the chat preference line needs dkj-specialists-alpha enabled, and a fallback when it is not

