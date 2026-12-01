## feat/4656-vault-schema-file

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

Inbound #4656: a markdown vault has no schema, so vault writers worked from memory of the Notion schema
and a new select value was silently accepted. A consumer now exports a schema file per database. One
shared page states the write rule, beside `settings-lookup.md`, and each vault writer links to it.

### CREATE

- [x] New `skills/agenda-sync/vault-schema.md` in `dkj-specialists-lifehub`: where the schema file is (a
  consumer-named folder), its format, what a writer does (follow field descriptions, write only listed
  choice values, report the rest), and the fallback when there is none.
- [x] `settings-lookup.md` points at it for the write side.
- [x] One linking sentence at the vault write of each writer: the manuals of the dossier placer and the
  link layer, and the skills `agenda`, `agenda-sync`, `ai-radar`, `inbox-sweep`, `inbox-sync`,
  `log-mental-block`, `notion-issues-sweep`, `task-phases`, `tasks-to-dossier`. `dossier-wordcount` is
  left out: it writes one number key the settings name, with no choice value to check.

### TEST

- [x] Diff read line by line: every link is relative and resolves to the new page; no frontmatter
  description changed; the page names no path, value, person or repo. The link and integrity gates run
  in `ship-pr`.

### DEPLOY: feat/4656-vault-schema-file

The lifehub skills and specialists that write into a markdown vault now read that database's schema
file first, where the consumer exports one: they follow each property's description and write a choice
value only if the schema lists it, reporting any other. Without a schema file nothing changes. The rule
is written once in
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md),
beside `settings-lookup.md`, and every vault writer links to it (#4656).

**Score:** 2

#### What makes this deploy extra special

A life-hub owner on a markdown vault who exports their database schemas gets the same guard Notion
gives: no skill writes a select value that is not in the list, so a typo or invented option no longer
lands silently in a card.

**Score:** 3

#### Pull Request

Lifehub vault writers follow a per-database schema file for field rules and choice values
