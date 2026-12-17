## fix/5263-restore-code-span-backticks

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

### CREATE

- [x] Ian's manual: `Subjects` and `Mine` are code spans again, and the over-long line is reflowed
- [x] `CHANGELOG.md`: the pending entries of #5259 and #5260 carry `Wiki` and `Subjects` as code again

### TEST

- [x] Read back by line: the four code spans are present, and no control byte was introduced (the edits went through the Edit tool, not a PowerShell string)

### DEPLOY: fix/5263-restore-code-span-backticks

The lifehub information architect's manual shows the layer folder names `Subjects` and `Mine` as code
again; a PowerShell string had dropped their backticks.

Cosmetic; it prevents a reader taking the folder names for prose words.

**Score:** 1

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

Restore the code-span backticks lost in #5259 and #5260

