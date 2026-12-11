## feat/trim-branch-doc-guidance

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

The owner asked to keep only the guidance lines the author (in practice a session) acts on, because the
block is written into every branch document and nobody reads it as a person.

### CREATE

- [x] Trim `StepsGuidance` in `entry-scaffold-lib.ps1` (plugin copy, mirrored to `scripts/lib/`): drop the dates, provenance, reasoning and the `DEVELOPMENT-portable.md` pointer; keep the marks, the four-heading shape, DEPLOY's timing and Score line, the `{1}` link sentence and the `{0}` audience paragraph with its one-hop clause
- [x] `entry-scaffold.tests.ps1`: the #1718 round trip plants its own guidance citation, since the trimmed block cites no issue

### TEST

- [x] `entry-scaffold`, `branch-entry-gate`, `new-branch-document` and `shared-scripts` suites green

### DEPLOY: feat/trim-branch-doc-guidance

The guidance block new-branch writes above every branch document's phases is about half as long. It keeps
only what the author acts on: the step marks, the four-heading shape, when DEPLOY is written and that its
reason goes above the Score line, where relative links resolve from, and who the audience tier's reader is.
The dates, the issue history behind each rule and the pointer to `DEVELOPMENT-portable.md` are gone; the
reasoning stays in the scaffolder's git history and the issues it cites. The block also cites no issue numbers
any more, which the issue-mention scan already read past (#1718).

**Score:** 2

#### What makes this deploy extra special

A session opening a new branch reads a shorter block, so it spends less context on it after the next plugin update.
Nothing changes in how a branch is created, gated or folded, and branch documents already open keep their old
block.

**Score:** 2

#### Pull Request

Trim the branch document's guidance block to the lines the author needs
