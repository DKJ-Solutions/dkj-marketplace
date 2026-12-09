## feat/4989-vault-check-about-aware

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

#4989: #4986 moved a Logbook entry's subject into one property, `About`, but `vault-check`'s
`check-links.ps1` still read the retired shape (`Dossier`/`Person`/`Issue`/`Story`/`Supplier`/`Folder`
plus strong links as subjects, a separate `Issue` property for the issue check).

### CREATE

- [x] `check-links.ps1`: `-SubjectProperty` and `-IssueProperty` replaced by `-AboutProperty` (default
  `About`) and `-RetiredProperty` (default `Dossier,Issue,Person`); `logbook-no-subject` reads `About`
  alone; new `logbook-about-not-note` (dead, folder note, `.base`, `_rules.md`, other file) and
  `logbook-retired`; `logbook-issue-outside` now reads `About` links that point into the issues folder.
- [x] `vault-check/SKILL.md` documents the new parameters and findings.
- [x] `scripts/tests/vault-check.tests.ps1`: the Logbook fixture rewritten to the `About` shape, with
  cases for each new finding.

### TEST

- [x] `vault-check.tests.ps1` standalone: 50 passed, 0 failed.

### DEPLOY: feat/4989-vault-check-about-aware

`vault-check` now checks Logbook notes in the `About` shape from
[#4986](https://github.com/DKJ-Solutions/dkj-marketplace/issues/4986): only `About` counts as the
subject, an `About` link to a folder note, a `.base`, a `_rules.md` or nothing is reported
(`logbook-about-not-note`), a leftover `Dossier`, `Issue` or `Person` is reported (`logbook-retired`),
and the issue check reads `About` links into the Issues folder. `-SubjectProperty` and `-IssueProperty`
are gone; `-AboutProperty` and `-RetiredProperty` replace them (#4989).

A hub that runs `vault-check` on its Logbook sees findings on entries still in the old shape, which is
what the manual already asks for since #4986. A call passing the removed parameters now fails.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

lifehub vault-check: make the Logbook checks About-aware

