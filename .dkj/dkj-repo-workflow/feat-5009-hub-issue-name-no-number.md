## feat/5009-hub-issue-name-no-number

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

### CREATE

- [x] `obsidian-issues-sweep`: the settings list names `<title>.md` as the default file-name pattern
  plus the number and id properties; the new-issue step reads the next number from the number
  property, never from a file name, sets both properties, and on a name collision in the year folder
  appends the id, `<title> (<prefix>-<n>).md`, with why the number left the name.
- [~] Ian's manual: dropped, a search finds no passage there that names a new hub issue file after its
  number; the naming rule lives in the sweep skill alone.

### TEST

- [x] Docs only: the diff was read against the issue's ask line by line; no script or test parses a hub
  issue's number from its file name. `ship-pr` runs the integrity gate and the suites.

### DEPLOY: feat/5009-hub-issue-name-no-number

In a vault hub, a new issue's file name no longer starts with its number: the default pattern is
`<title>.md`, and the number lives in the `Number` and `id` properties (#5009). `obsidian-issues-sweep`
takes the next number from the number property, never from a file name, and appends the id where a
title is already taken in its year folder.

**Score:** 3

#### What makes this deploy extra special

A life-hub owner reads issue titles without a number in front in the Issues base, which already shows
the id and sorts on the number. A hub that keeps the old pattern in its settings keeps working.

**Score:** 2

#### Pull Request

lifehub: a vault hub issue's file name drops its number in front

