## feat/4975-hub-issue-logbook-notes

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

Carry the owner's decisions of 2026-12-09 (comments on #4966) into the shared rule: whoever opens a hub
issue writes an observation Logbook note linking it, whoever closes it writes an action note, and
neither carries a Dossier.

#### Built to the latest decision, not the issue body alone

The 10:17 comment on #4966 amends the body: the closing note also carries the `Issue` field, pointing
at the same issue note (not the issues `.base`), so it is built that way. The same comment's broader rule
(every Logbook note links a subject, for `tasks-to-dossier`, `log-mental-block`, `inbox-sweep`) is
addressed to #4966 and stays there.

### CREATE

- [x] Ian's manual: a new Update bullet carrying the full rule (issue property, observation on open,
  action on close linking the same issue, no Dossier, derived kind column).
- [x] `specialist-shared/hub-issues-tracker.md`: one bullet pointing at the manual; regenerated into
  the seven lifehub subagents with `build-agent-defs.ps1`.
- [x] `obsidian-issues-sweep`: step 3 gains the closing note (step 4 of the close), the new-issue
  paragraph gains the opening note.
- [x] `agenda-sync/hub-findings.md`: a new issue from an unattended run gets its opening note.

### TEST

- [x] `build-agent-defs.ps1` regenerated the shared block into 7 subagents; the gate's `-Check` runs
  in ship-pr.

### DEPLOY: feat/4975-hub-issue-logbook-notes

In a life hub, opening a hub issue now writes an observation note in the Logbook that links the issue,
and closing it writes an action note linking the same issue; neither carries a Dossier, so they stay
out of every dossier's Logbook table
([#4975](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4975)). Ian's manual holds the
rule, the shared hub-tracker block points at it in every lifehub subagent, and `obsidian-issues-sweep`
and the unattended routines' finding page write the notes.

**Score:** 2

#### What makes this deploy extra special

A life-hub owner's Logbook now shows when a problem with the hub was seen and when it was solved,
instead of hub repairs leaving no line in the timeline.

**Score:** 2

#### Pull Request

lifehub: opening a hub issue writes a Logbook note with an Issue link, closing it writes an action note

