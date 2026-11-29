## feat/4575-github-issues-sweep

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

Resolves #4575.

### CREATE

- [x] Move `issues-sweep`, `issues-sweep-decisions` and `issues-sweep-reviews` to their `github-` names
- [x] Rewrite every live reference (scripts and their plugin mirrors, tests, skills, CONTRIBUTING-portable, ADOPTION, lenses); release history left as written
- [x] Admin's logbook recognises the new name and both former ones, with tests for the new name and its sibling
- [x] A redirect skill under each old name for one release; its removal is #4576

### TEST

- [x] `check-plugin-integrity.ps1`: 0 errors
- [x] Suites logbook, open-issues-gate, pr-body, claim-issue, shared-scripts green

### DEPLOY: feat/4575-github-issues-sweep

The three sweep skills are now `github-issues-sweep`, `github-issues-sweep-decisions` and `github-issues-sweep-reviews`, so the name says which tracker a sweep works off now that a Notion sweep is on its way (#4569). Every script, test and doc that named them follows, and Admin's logbook keeps cutting runs recorded under the old names.

**Score:** 2

#### What makes this deploy extra special

Whoever runs a sweep types `/dkj-repo-workflow:github-issues-sweep` (and `-decisions`, `-reviews`) from this release on. The old commands still work for one release as redirects that say so, and go in the release after (#4576).

**Score:** 3

#### Pull Request

Rename the issues-sweep skills to github-issues-sweep

