## feat/5375-wordcount-skip-trail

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

Inbound #5375: `count-words.ps1` counted a dossier's trail section (the `> [!logbook]` list of linked log
notes under `## Log`/`## Logbook`) as prose, measured at about 800 of 6,624 words (12%) in one consumer
dossier, growing with every log. Found while reading: `dossier-audit` already left that section out of its
*hedge* check, but its *oversized* count used the whole body. Shape chosen: the issue's first option, a
`-SkipSection` switch, because it also covers a trail written as a plain list rather than a callout.

### CREATE

- [x] `count-words.ps1`: `Remove-DossierSection` (pure, fence-aware, a `## ` section up to the next
      `# `/`## ` heading) and `-SkipSection` (comma-separated, exact, case-insensitive).
- [x] `audit-dossiers.ps1`: lifts `Remove-DossierSection` beside `Get-DossierWordCount` by the same syntax
      tree route and counts each body without its `-LogbookHeading` section.
- [x] `dossier-wordcount/SKILL.md`: the call line passes `-SkipSection` with the hub's trail heading.

### TEST

- [x] `dossier-wordcount.tests.ps1`: five cases (with and without, subheadings, case and marks, a `#`
      heading ending it, a fenced heading and a near-miss name); expected values computed by running the
      counter.
- [x] `dossier-audit.tests.ps1`: the audit's *oversized* count equals `count-words -SkipSection 'Log'`
      on the Big house fixture, and is below the full count. The suites run in `ship-pr`'s gate.

### DEPLOY: feat/5375-wordcount-skip-trail

Inside this repo the change is one function and one switch in `count-words.ps1`, its lift into
`audit-dossiers.ps1`, and both suites.

**Score:** 2

#### What makes this deploy extra special

A dossier's word count no longer counts its trail, the list of linked log notes under its Log heading.
That list is navigation, and it grew with every log, measured at 12% of one dossier's count. The split
threshold now measures the prose it is meant for, and `dossier-audit`'s *oversized* finding uses the same
number (#5375).

**Score:** 3

#### Pull Request

dossier-wordcount can leave the trail section out of the count
