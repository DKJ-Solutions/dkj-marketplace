## feat/5406-writing-structure-block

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

Issue #5406 (inbound, from a consumer hub's owner): no manual says how to judge whether a piece's structure is good.
One shared source for the four specialists who write or review longer text, as a shared agent-def block. The
report-only structure check it also proposed for `dossier-audit` is script work, split off as #5412.

### CREATE

- [x] `specialist-shared/writing-structure.md`: six questions, a per-form table, and the scope (informative forms only, a manual's fixed part order holds, a reviewer reports rather than rewrites).
- [x] Sentinels in the subagent defs of Ian (04-03), Auden (06-30), Edith (06-17) and Tessa (06-16), filled by `build-agent-defs.ps1`.
- [x] The README's list of shared blocks names the new one, twenty-two in all.

### TEST

- [x] `build-agent-defs.ps1 -Check`: all shared blocks in sync with the source.
- [x] The block is 1,290 bytes, and it loads only when one of the four specialists runs, never on the always-on path.
- [x] A search of the plugins for existing structure principles (inverted pyramid, Minto, MECE, Diataxis, Strunk) finds none, so nothing is duplicated.

### DEPLOY: feat/5406-writing-structure-block

Ian, Auden, Edith and Tessa now share one set of six questions for judging a longer text's structure, asked before
writing and again after extending it: who reads it, what comes first, one question and one kind of text per chapter,
chapters that belong at the same level, statements still true and stated once, and what can go. A small table gives
the answers per form (encyclopedic page, biography chapter, page about one thing, report). Fiction and lyrics fall
outside it.

**Score:** 3

#### What makes this deploy extra special

A note can meet every rule on its parts and still read as a mess. These specialists now check the structure itself,
and the copy editor reports a failed question as a finding.

**Score:** 2

#### Pull Request

Shared writing-structure questions for Ian, Auden, Edith and Tessa

