## feat/5412-dossier-audit-structure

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

#5412, split off #5406: two measurable structure signals in `dossier-audit`, report-only. Its park said the
chapter limit had to be measured on a real hub first; this machine reaches one, so the measurement was
taken here (counts only): 95 of 3,724 notes had chapters, 13 of them eight or more `##` at one level, the
note that prompted #5406 ten. The hub's status chapter dates itself in ISO or in words (`19 december
2026`), and its Logbook lines sit in a callout with a bold date, which the trail-line regex missed.

### CREATE

- [x] `audit-dossiers.ps1`: `-MaxChapters` (per level: `##` of the page, `###` under each `##`; Logbook
  and See also not counted; off at 0), `-StatusHeading` (newest date in that chapter against the newest
  trail line; reports older or undated), `-MonthName` (twelve names, refused otherwise), section 7
  `structure:` and its totals counter.
- [x] Trail-line date regex accepts the callout (`> - `) and a bold date, so the newest log line is found in
  the hub's own form; this also feeds the existing waiting-status age.
- [x] `SKILL.md`: the three settings, the flags, ranked item 7 with the shared structure questions and the
  measured first limit of 7.

### TEST

- [x] `scripts/tests/dossier-audit.tests.ps1`: 50 passed, 0 failed (chapter limits at and over, `###`
  groups, fenced headings, off at 0; status ISO, month-name, same-day, undated, no trail line; callout +
  bold trail line; the `-MonthName` refusal; totals line).
- [x] Read-only run on the consumer hub with limit 7 and its Dutch month names: 17 `structure:` findings
  over 3,724 notes, among them the one status chapter a day behind its log and the one without a date.

### DEPLOY: feat/5412-dossier-audit-structure

`dossier-audit` reports two structure signals: too many chapters at one level, and a status chapter
older than the note's newest log line. It also reads Logbook lines written in a callout with a bold date.

**Score:** 2

#### What makes this deploy extra special

Give `dossier-audit` a chapter limit and the word your hub uses for its status chapter, and it names
the notes that grew too many chapters side by side and the status chapters the log has overtaken. Your
hub's month names let it read a date written in words. Where your Logbook sits in a callout, the
waiting-status age now works for those notes too. Without the new settings nothing changes.

**Score:** 2

#### Pull Request

dossier-audit reports chapters at one level and a stale status chapter

