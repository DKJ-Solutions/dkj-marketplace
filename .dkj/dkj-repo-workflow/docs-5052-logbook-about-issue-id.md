## docs/5052-logbook-about-issue-id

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

Inbound #5052, the owner's decision: an issue linked in a Logbook note's `About` shows its id
(`<prefix>-<n>`) as the link text, so the About column does not mix ids and long titles.

### CREATE

- [x] Ian's manual, *Every Update names its subject in `About`*: the link-text rule, with the measurement.
- [x] `obsidian-issues-sweep` (the closing and opening Logbook notes) and `agenda-sync/hub-findings.md`
  (the opening note of a hub finding): each About link to the issue names the id as its text.

### TEST

- [x] Docs only: ship-pr's integrity and link checks cover it.

### DEPLOY: docs/5052-logbook-about-issue-id

A Logbook note that links a hub issue in `About` now shows the issue's id as the link text, in Ian's
manual and in the skills that write those notes; a story, fact or person there keeps its name (#5052).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

An issue in a Logbook note's About shows its id as link text

