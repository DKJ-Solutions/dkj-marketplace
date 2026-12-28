## feat/5477-ai-radar-verdict-apart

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

Issue #5477: let the settings declare that a radar item's verdict lives in a list note apart from the
item. The rules load only for a hub that declares it, so they go on a page beside the skill.

### CREATE

- [x] `ai-radar/verdict-apart.md`: the dry news note, the verdict line, duplicates, judging, the close
- [x] `ai-radar/SKILL.md`: the setting, and the pointer to that page
- [x] `tip-check/SKILL.md`: the radar records the verdict where it keeps it; the tip's note is not edited

### TEST

- [x] Copy edit (Edith) and security read (Sebastian) on the diff
- [x] No script changed; the lint and test gates run in `ship-pr`

### DEPLOY: feat/5477-ai-radar-verdict-apart

`ai-radar` can now keep the verdict on the owner's setup apart from the news item. Where the settings
declare it, a new item is a note in a general news folder that never changes after its run, and the same
run adds one verdict line to a property of a list note, in the format of that list's schema file. The
judging pass rewrites that line and never the note. The rules are on `ai-radar/verdict-apart.md`, read
only by a hub that declares it; every other hub works as before.

**Score:** 3

#### What makes this deploy extra special

A vault that shares one news folder across subjects and vendors no longer needs its own settings text to
work around the skill, and everything about the owner's own setup stands in one list.

**Score:** 3

#### Pull Request

ai-radar: keep the verdict apart from the news item
