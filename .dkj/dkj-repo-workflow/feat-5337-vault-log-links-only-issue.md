## feat/5337-vault-log-links-only-issue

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

Ian's manual already hangs a log about the hub's structure on an issue (*Every Update names its subject
in `About`*), but never said that such a log stays out of the notes it touched. Say it there, in the
placement bullet that points at it, and in `obsidian-mine-audit`'s trail check.

### CREATE

- [x] Ian's manual, *Every Update names its subject in `About`*: a log about the vault itself links only
  its issue, with the test and the measurement from #5337.
- [x] Ian's manual, *A placement writes its own action log*: the vault's upkeep joins structure and
  settings as a change that names only its issue.
- [x] `obsidian-mine-audit/SKILL.md`: the trail check says a change to what a chapter says writes its
  log, and an upkeep round leaves the chapter's trail alone.

### TEST

- [x] Docs only. The gates run through `ship-pr`.

### DEPLOY: feat/5337-vault-log-links-only-issue

A life hub's log about the vault itself (a rename round, a property made uniform, a structure change)
now links only its hub issue in `About`, never the notes the round touched, so dossiers keep a trail
that tells their subject's story rather than the vault's upkeep. A log that changes what a note says
keeps that note in `About` as before. The rule is in Ian's manual, and `obsidian-mine-audit` reads the
chapter trail the same way.

**Score:** 3

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

dkj-specialists-lifehub: a log about the vault itself links only its issue

