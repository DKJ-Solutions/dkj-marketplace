## feat/5012-issue-and-report-language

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

Inbound #5012: the sweep settings carry one `Language`, used both for text written into an issue and
for the chat report, so a hub with English issues and an owner working in another language gets one of
the two wrong. Split it into an issue language and a report language, with `Language` as the fallback
for both.

### CREATE

- [x] `obsidian-issues-sweep` step 0 names the issue language and the report language, with `Language`
  as the fallback; step 5's report follows the report language.
- [x] `obsidian-issues-sweep-decisions` reads both: decision lines and *dropped* in the issue language,
  its report in the report language.

### TEST

- [x] Doc-only change in two skill pages; no script or test reads this wording (searched the suites).
  The gates run under `ship-pr`.

### DEPLOY: feat/5012-issue-and-report-language

`obsidian-issues-sweep` and `obsidian-issues-sweep-decisions` now read two languages from their
settings: an issue language for everything written into an issue (closing lines, questions, decision
lines) and a report language for the chat report and the decision menu. A settings note that names
only `Language` keeps working, since it stands in for whichever of the two is missing (#5012).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner who keeps the hub's issues in English while working in another language adds
`Issue language` and `Report language` to the sweep's settings note, and the report comes out in their
own language again.

**Score:** 2

#### Pull Request

obsidian-issues-sweep: separate the language of the issues from the language of the report

