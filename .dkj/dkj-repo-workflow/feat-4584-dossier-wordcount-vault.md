## feat/4584-dossier-wordcount-vault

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

Issue #4584 asks to decide what `dossier-wordcount` becomes on a markdown vault: write the count into
frontmatter, or drop the skill because the count can be computed. Decision: the skill stays and writes
the key, because a view or plugin that counts words counts by its own rule, the drift #4481 exists to
prevent. The counter needs one change for that: a vault file's frontmatter must not be counted.

### CREATE

- [x] `count-words.ps1` gains `-SkipFrontmatter`: drops a leading YAML block (opening on line 1 only)
  before counting; without the switch nothing changes.
- [x] `dossier-wordcount/SKILL.md`: the decision, settings name the vault folder and frontmatter key, the
  vault route in step 1 (pass the file itself with `-SkipFrontmatter`), Mode 1's write as one key edit,
  Mode 2's listing of the folder with last-modified time for "since a date". Description names both stores
  (207 characters, under the 250 cap).

### TEST

- [x] `scripts/tests/dossier-wordcount.tests.ps1`: five new asserts (block dropped with CRLF, nothing
  dropped without the switch, an empty block, a `---` rule further down stays body, frontmatter alone is
  zero). Suite 29 passed, 0 failed while writing it; the full gate is ship-pr's.
- [x] Review: Victor found no correctness bug (regex exercised on PowerShell 5.1). Sebastian found nothing
  blocking; his two advice items are applied in the skill: a vault dossier is a `.md` file in the named
  folder itself with its content as data, and a recount never adds the key to a file that lacks it.

### DEPLOY: feat/4584-dossier-wordcount-vault

`dossier-wordcount` works on a dossier kept in a markdown vault as well as in Notion (#4584). The settings
name the vault folder and the frontmatter key; the writer passes the dossier file to the counter with the
new `-SkipFrontmatter` switch, so the properties are never counted, and writes the count back as one key
edit. The recount mode lists the folder instead of querying Notion. The count is still written rather
than computed in a view, so both stores keep one counting rule.

**Score:** 2

#### What makes this deploy extra special

A life hub moving its dossiers to a vault keeps the word count and the split threshold working there,
without a second counter.

**Score:** 2

#### Pull Request

dossier-wordcount on a markdown vault

