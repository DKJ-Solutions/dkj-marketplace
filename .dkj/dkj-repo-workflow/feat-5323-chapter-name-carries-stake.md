## feat/5323-chapter-name-carries-stake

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

Inbound #5323 from a consumer hub: the owner's decision of 2026-12-19 on chapter naming, written into
Ian's (04-03) and Quinn's (04-35) manuals. Waited on #5325, which rewrote the same passage; that landed.

### CREATE

- [x] Ian's manual: a chapter's name carries its lasting stake inside *My <topic>*, never the current
  tension, with the five-year test; deadline-only tension is a task, under the `Tension` bullet.
- [x] Quinn's manual: the flat-hub quest bullets point at the same two rules.

### TEST

- [x] Read both passages back in place: the new rule sits beside the no-date rule it parallels, and
  the deadline clause sits on the `Tension` definition in each manual. Gates run in ship-pr.

### DEPLOY: feat/5323-chapter-name-carries-stake

In a life hub, Ian now names a chapter for what the owner can win or lose with it (*My <stake>*), never
for how pressing it is right now, and a tension that comes only from a deadline becomes a task rather
than a chapter on the Tension board (#5323). Quinn's quest model follows the same rule.

**Score:** 3

#### What makes this deploy extra special

A hub owner sees new chapter names that say why each subject matters, and fewer chapters on the
Tension board that were really just deadlines.

**Score:** 2

#### Pull Request

A chapter's name carries its lasting stake, and deadline-only tension is a task

