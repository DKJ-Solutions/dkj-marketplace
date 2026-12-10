## feat/5036-dossier-audit-skill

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

[#5036](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5036): nobody periodically reviews the
dossiers already in a life hub; every check looks at the page being written now. A new lifehub skill for
Ian, `dossier-audit`, measures a folder as a whole and ranks proposals; it changes nothing.

#### Scope

Vault only, as the parking comment left open: on a Notion store the skill stops with one line, and
Notion is a second step. The measuring script reuses `count-words.ps1`'s `Get-DossierWordCount`, lifted
by its syntax tree, so there is no second counting rule (#4481).

### CREATE

- [x] `skills/dossier-audit/audit-dossiers.ps1`: read-only; six checks (sub-item, fork, stub/oversized,
      missing sections, naming patterns, dated statements incl. stale waiting status from the Logbook)
- [x] `skills/dossier-audit/SKILL.md`: settings, the run, and how Ian ranks the proposals
- [x] Ian's manual points at the skill; `settings-lookup.md` lists it

### TEST

- [x] `scripts/tests/dossier-audit.tests.ps1` (29 asserts, green), registered in `suite-groups.json`
- [x] Review (code, security, copy edit): an impossible trail date no longer stops the audit, a version
      number is no date, a file under a junction is not read, a fence closes only on its own marker (the
      fence-lib guard); each has an assert
- [x] `check-plugin-integrity.ps1`: 0 errors

### DEPLOY: feat/5036-dossier-audit-skill

A life hub's dossiers get a periodic editorial review: the new `dossier-audit` skill reads a vault folder
of dossiers as a whole and lists stubs that are really an item of another page, year-split forks,
oversized pages, missing required sections, mixed title patterns and dated or stale statements. Ian
ranks them as proposals; nothing is written until the owner picks.

**Score:** 3

#### What makes this deploy extra special

A lifehub owner can now ask for one pass over a whole folder and get the clean-up list a manual
editorial round took a session to produce.

**Score:** 3

#### Pull Request

A lifehub dossier-audit skill reviews a folder of dossiers as a whole
