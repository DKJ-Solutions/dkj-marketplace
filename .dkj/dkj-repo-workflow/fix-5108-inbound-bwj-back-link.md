## fix/5108-inbound-bwj-back-link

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

Issue #5108, decided as option B (maikel-bwj, 2026-12-14): `bwj` stays on inbound issues about the
extension. The repair goes into report-issue's cross-repo filing route: an issue a store session files on
the source repo writes the GitHub half too (the `## Why bwj` section at the create, then step 3's
`Asana:` line and `asana-task` marker), because the card was already being made.

### CREATE

- [x] `skills/report-issue/SKILL.md` step 3: a paragraph on filing on the source repo from a store session. It covers `--repo` on every call, `## Why bwj` named after the source repo's label rather than the store's `Get-ReachLabel`, and the back-link appended to that issue, with the #5104 measurement.

### TEST

- [x] Doc-only change to a skill page; no script or hook behaviour changes. `ship-pr`'s gate judges the page (links, integrity).
- [x] Placed at the end of step 3, clear of the hunks open PRs #5103 and #5105 make in the same file.

### DEPLOY: fix/5108-inbound-bwj-back-link

`report-issue` now says what a store session owes when it files an inbound issue about this extension
on `DKJ-Solutions/dkj-marketplace` (#5108). That issue carries `bwj`, so it also takes the
`## Why bwj` section at the create, and step 3's `Asana:` line and `asana-task` marker once the card
exists. Each `gh` call goes to that repo. Before this, the store session made the card but left the issue
unlinked, and every next session in the source repo opened on an `[ERROR]` for a card that existed.

**Score:** 2

#### What makes this deploy extra special

N/A: it changes which writes a filing session makes, not what a user of the plugins sees.

**Score:** N/A

#### Pull Request

report-issue: a cross-repo filing on the source repo writes its back-link and Why bwj

