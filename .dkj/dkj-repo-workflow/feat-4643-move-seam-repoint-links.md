## feat/4643-move-seam-repoint-links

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

- [x] Verify #4643's reason against `move-seam.ps1`: it rewrites the import line and the repo-config path only, and its header's "the folder keeps its depth, so every link still resolves" does not hold for a link to a `.claude/` sibling
- [x] Split the scaffold lens-line half off as its own subject: #4645

### CREATE

- [x] `seam-links.ps1` beside the scripts: plan the repoints before the move (resolve against the old location, map into the new folder, re-derive from the new location), write after it; link targets only, fences skipped
- [x] `move-seam.ps1` step 4 (the links) and step 5 (name, never write, `.claude/settings*.json` and `.gitignore` lines still naming the old folder)
- [x] `migrate-team-family.ps1`: the same plan around its own `.dkj/dkj-subagents/` move
- [x] `sync-roster` SKILL page: the two scripts' descriptions follow

### TEST

- [x] `move-seam.tests.ps1`: outside-in (rule, deeper README), inside-out to `.claude/rules/` incl. a reference definition and CRLF, and the links that must stay byte for byte (lens to lens, repo root, URL, anchor, fence, prose); 42 passed
- [x] `migrate-team-family.tests.ps1`: an outside-in link across the `.dkj/` rename; 39 passed
- [x] Review (Victor, Sebastian, Edith): the stale write over `CLAUDE.md`'s repointed import fixed (each file re-read at write time, regression test added); symlinked, out-of-root and non-UTF-8 files skipped (test added); git absent falls back to the walk; quoted paths skipped; Edith's wording fixes applied

### DEPLOY: feat/4643-move-seam-repoint-links

`move-seam.ps1` and `migrate-team-family.ps1` now repoint the relative markdown links a seam move breaks,
which until now each consumer repaired by hand after the migration (#4643). A link from outside the seam
into it gets the new folder; a link from inside it out to a sibling under `.claude/` gets the extra climb
and the `.claude/` segment its new depth needs. Lens-to-lens links, links to the repo root, URLs, anchors,
fenced examples and prose are left byte for byte. A `.claude/settings*.json` or `.gitignore` line that
still names the old folder is reported, not rewritten. The shared logic lives in one helper,
`seam-links.ps1`, beside the two scripts.

**Score:** 3

#### What makes this deploy extra special

A maintainer who still has to move a seam no longer finds dead links after the migration, or a red
integrity gate on links into the old folder. Most consumers have already migrated and repaired theirs by
hand, so the reach is narrow.

**Score:** 2

#### Pull Request

move-seam repoints relative links into and out of the moved seam

