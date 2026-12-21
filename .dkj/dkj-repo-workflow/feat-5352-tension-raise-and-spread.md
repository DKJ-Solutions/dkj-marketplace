## feat/5352-tension-raise-and-spread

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

Inbound #5352 (owner's decision 2026-12-21, plus the same-day comment): a content edit to a chapter
page sets its Tension to `tension-8`; the pages are spread evenly over the eight levels with a cascade
that replaces "only the owner lowers Tension". `obsidian-mine-audit` owns every chapter tension rule
(#5333), so the rule and a report-only plan script live there and the writers point at it.

Resolved where the issue was silent: the cap is ceil(N/8); level 1 has no cap (nothing drops below
it); a page with no dated trail line counts as oldest; a tie breaks on the page's relative name.

### CREATE

- [x] `audit-mine.ps1`: new `-Raise` parameter set printing the cascade plan (`set:` lines, `colour:` lines for every threshold crossing), and a `spread:` check in the `-Folder` run
- [x] `obsidian-mine-audit/SKILL.md`: the rule section *Tension: a content edit raises it, the levels stay even*, the `-Raise` line and the `spread:` check
- [x] Ian's and Quinn's manuals: the quest's Tension points at the rule; "the owner lowers Tension" replaced by the cascade
- [x] Writers pointed at the raise: `tasks-to-dossier`, `inbox-sweep`, `log-mental-block`, `agenda`, `ai-radar`

### TEST

- [x] `scripts/tests/obsidian-mine-audit.tests.ps1` green locally after the build (77 passed, 0 failed), with cases for the cap, a raise with and without a cascade, a two-level cascade picking the oldest trail, a page without a trail, the name tie-break, colour crossings both ways, the already-at-top case, the refusals, and the folder-run `spread:` finding; `check-script-contract.ps1` 0 errors
- [x] Diff read by the claimant: cascade drops one page per level, never the entering page; links resolve to the new section's anchor

### DEPLOY: feat/5352-tension-raise-and-spread

Inside this repo the change is a new report-only mode of `audit-mine.ps1` with its tests, the rule section on the `obsidian-mine-audit` skill page, and one pointer each in two manuals and five writer skills.

**Score:** 2

#### What makes this deploy extra special

A life hub's chapter pages now move on the Tension scale by themselves. Every writer that adds content about a chapter (a new log whose trail line lands on it included) sets that chapter to `tension-8`, and the other chapters cascade down so that each level holds at most an eighth of the pages. The page that drops is the one whose newest trail line is oldest. The owner no longer lowers Tension by hand, but still picks every colour that a crossing of the threshold asks for, in the same turn. `obsidian-mine-audit -Raise` prints the plan to apply, and its folder run reports a level that has drifted past its share (#5352).

**Score:** 4

#### Pull Request

Lifehub: a content edit raises a chapter's Tension to the top, and the levels stay evenly spread

