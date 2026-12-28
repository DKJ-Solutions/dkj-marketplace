## feat/5458-ai-radar-folder-topic

> **Marks:** `- [ ]` open, `- [x]` done, `- [~]` dropped with the reason on the line. open-pr and
> ship-pr refuse while any step is still open, and there is no `-Force`.
>
> **FOUR `###` HEADINGS, AND NEVER A FIFTH** -- PLAN, CREATE, TEST, DEPLOY. Anything else is a
> `####` under one of them; a note about this branch goes under the first of the four, never above it.
>
> **DEPLOY takes no steps and is WRITTEN LAST**, once TEST says what the branch did: it travels verbatim
> into `CHANGELOG.md` at the merge. Only the PR title under it is written at creation. In each tier, write the reason
> for the score ABOVE the Score line -- anything below it is discarded.
>
> Relative links in that text resolve FROM THIS DIRECTORY -- `CHANGELOG.md` sits here too, so
> write each path exactly as it reads in this file.
>
> For tier 2 audiences: the user who relies on what this repo ships, and decides whether to take the next version -- a subscriber of a service, or the user of a tool, its own maintainer included. That reader and nobody else -- what matters only inside this repo belongs under the first
> `**Score:**`; if the change does not reach that reader, N/A is a complete answer. **One hop and no
> further:** where that reader is itself a business, score against the party that runs the upgrade,
> never its own customers.

### PLAN

Inbound #5458: a consumer vault moved its product items to a folder with one note per item, and
`ai-radar` only knew items as `###` sections under a marker line on a topic page. The skill's settings
get a per-topic page-or-folder choice; the folder mode reuses the existing schema-file and grouping
rules (`vault-schema.md`, Ian's manual) rather than restating them.

### CREATE

- [x] `ai-radar/SKILL.md`: the settings name per topic whether it is a page or a folder
- [x] New subsection *A topic that is a folder*: a new item is a new file (grouping subfolder, name,
  properties and body from the schema file; no schema file means stop), an addition edits the note at
  the top of its body, property fields are not repeated in the body, newest-first is the date property
- [x] Mode 1 step 2: the duplicate search covers every topic folder, recursively, file names included

### TEST

- [x] Read back against the issue's four asks: new file, edit of the note, duplicate search, no fields
  repeated in the body -- each has its line. Doc-only change; the gates run in `ship-pr`.

### DEPLOY: feat/5458-ai-radar-folder-topic

`ai-radar` now supports a topic kept as a folder with one note per item, besides a topic page with
items as sections. The settings declare it per topic. A new item becomes a new note in that folder, in its
grouping subfolder, with its name, properties and body taken from the folder's schema file. An addition
edits that note, and the duplicate search covers the folder.

**Score:** 3

#### What makes this deploy extra special

A vault that keeps its radar items as separate notes, sortable by product, verdict and date, no longer
needs its own settings file to work around the skill, and its topic pages stop growing past the split
threshold.

**Score:** 3

#### Pull Request

ai-radar: support a topic that is a folder with one note per item

