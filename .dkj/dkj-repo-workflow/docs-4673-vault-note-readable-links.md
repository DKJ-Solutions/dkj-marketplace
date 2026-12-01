## docs/4673-vault-note-readable-links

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

Inbound #4673: a session points the owner at a vault note with the raw `obsidian://open?...` URI,
which buries the note's name in percent-encoding. Verified on pickup: no file in
`dkj-specialists-lifehub` says how to name a vault note in a reply, and five report steps said only
"in the vault, the file's name". One canonical rule in Ian's manual (where the vault rules already
live and every vault skill already points), a pointer in Onyx's manual, and a one-clause pointer in
each vault-mode skill's report step rather than nine copies of the rule.

### CREATE

- [x] Ian's manual: *In a reply, a vault note is named by its readable path, never by its raw URI*
- [x] Onyx's manual: pointer to that rule for a node he reports
- [x] Report steps of `agenda-sync`, `agenda`, `ai-radar`, `dossier-wordcount`, `inbox-sweep`, `inbox-sync`, `log-mental-block`, `notion-issues-sweep`, `task-phases`, `tasks-to-dossier` point at it

### TEST

- [x] Copy edit (Edith) on the diff
- [x] Lint and test gates via `open-pr`

### DEPLOY: docs/4673-vault-note-readable-links

Ian's manual now says how a vault note is named in a reply: by its vault-relative path without `.md`, as a markdown link whose label is that path and whose target is the app's URI, never the bare `obsidian://` URI with its percent-encoded name (#4673). Onyx's manual and the report step of every vault-mode skill (`agenda-sync`, `agenda`, `ai-radar`, `dossier-wordcount`, `inbox-sweep`, `inbox-sync`, `log-mental-block`, `notion-issues-sweep`, `task-phases`, `tasks-to-dossier`) point at that one rule.

**Score:** 1

#### What makes this deploy extra special

The owner of a life hub on a markdown vault reads `Dossiers/Wedding` in a report instead of `obsidian://open?vault=...&file=Dossiers%2FWedding`, and the link still opens the note; the local bridge in their own lens can go.

**Score:** 2

#### Pull Request

Name a vault note by its readable path in a reply
