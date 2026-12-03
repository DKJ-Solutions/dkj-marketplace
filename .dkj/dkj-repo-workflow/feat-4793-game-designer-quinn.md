## feat/4793-game-designer-quinn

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

The owner confirmed Quinn, Game Designer, id 04-35, in the life-hub team (#4793).

### CREATE

- [x] Agent def `specialist-04-35-subagent.md` with the shared blocks built in, and the portable manual `specialist-04-35-manual.md`
- [x] Registered in the life-hub `plugin.json`, and every roster line that counted six (marketplace, README, ADOPTION)
- [x] The boundary written on both sides: Hugo's and Rutger's manuals name Quinn
- [x] After #4798 lands: merge `main`, wrap 04-35's placement bullet in the `lifehub-placement-boundary` sentinels (keep "You deliver the design;" as a local bullet), run `scripts/agents/build-agent-defs.ps1`, and make the README's block list say five workers

### TEST

- [x] `check-plugin-integrity.ps1`: 0 errors
- [x] Reviews: Sebastian (no findings), Edith (lens pointer aligned with the siblings), Ravi (no blocker; the five-fold life-hub placement bullet filed as #4797)

### DEPLOY: feat/4793-game-designer-quinn

The life-hub team gains a seventh specialist, Quinn 🗺️ (04-35), a game designer who turns a large,
deadline-free personal project into an MMORPG-style questline: chapters and quests with one completion
condition each, XP, levels, unlocks and real-life loot, pacing with early wins, and the fields and views
that show it in the hub. Rewards follow real progress only, and nothing punishes the player for a pause:
no streak resets, no lost XP.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner stuck in front of a big project can ask Quinn to design it as a questline that shows the
whole route and makes the next step feel worth doing.

**Score:** 3

#### Pull Request

A new life-hub specialist: Quinn, a game designer for questlines and reward loops
