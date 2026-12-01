## feat/4664-asana-message-names-assignee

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

#### Scope

#4664: the `asana-closed-message` comment names the issue's assignees in its header, because
`ASANA_PAT` is one person's token and Asana credits every comment to that person. Assignees, not the
event's sender (a `Closes #n` closes on behalf of whoever merges). Declined: a bot account, a token per
person.

### CREATE

- [x] `asana-closed-message.ps1`: `-IssueAssignees` (`ISSUE_ASSIGNEES`, JSON array), `Get-ClosedMessageHeader -Assignees`, new `Get-ClosedMessageHeaderHtml` (mapped login -> `<a data-asana-gid="..."/>` mention, unmapped -> escaped login), new `Get-RepoAsanaUserMap` (reads the optional `Get-AsanaUserMap` seam as text, never runs it); closed, on-hold and reopened messages all carry it. No assignee keeps the #2656 header byte for byte.
- [x] `templates/asana-closed-message.yml`: passes `ISSUE_ASSIGNEES`. A workflow placed before this passes nothing and keeps today's header.
- [x] `README.md` documents the `Get-AsanaUserMap` seam beside `Get-AsanaProjectGid`; `WORKFLOW-portable.md` names the suffix.

### TEST

- [x] `dkj-repo-workflow-bwj.tests.ps1`: about 21 new asserts (map parsing, header cases, mention in all three HTML messages, no-assignee output unchanged, template env line); 1142 asserts, 0 failed. `template-selfcontained` and `closed-message-sessioncheck` suites green. `Invoke-Main`'s wiring is not exercised by the suite (it never runs the main flow).

### DEPLOY: feat/4664-asana-message-names-assignee

The Asana comment `asana-closed-message` posts now names the issue's assignees after its header (`— GitHub automation 🤖, for <login>`), mentioning them in Asana where the repo's new optional `Get-AsanaUserMap` maps their GitHub login to an Asana user (#4664). A deliberate amendment of the #2656 header wording; an issue without an assignee keeps the header unchanged.

**Score:** 2

#### What makes this deploy extra special

A BWJ store's colleagues who read only Asana now see who did the work on a closed, on-hold or reopened ticket instead of every message reading as the token owner's. To get it, re-copy `asana-closed-message.yml` from the template (the session check reports it as differing) and optionally add `Get-AsanaUserMap` to `scripts/repo-config.ps1` for clickable mentions.

**Score:** 3

#### Pull Request

asana-closed-message: name the issue's assignee in the Asana comment

