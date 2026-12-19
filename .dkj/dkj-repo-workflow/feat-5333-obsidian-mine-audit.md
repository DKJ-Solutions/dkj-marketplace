## feat/5333-obsidian-mine-audit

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

[#5333](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5333): the rules of a life hub's own-life
folder (Mine) were spread over Ian's manual, Quinn's manual, the hub's schema and a dozen issues, and a
session wrote an exception into the hub's schema in the owner's name. A new lifehub skill for Ian,
`obsidian-mine-audit`, owns those rules: a read-only script for the mechanical half, a rubric for the
judgement half, and a hard rule that it never grants an exception.

#### Scope

Vault only. Every hub value (prefix, need nouns, replaceable words, colour model, headings) comes from
the hub's settings; the plugin names none. Ian's and Quinn's manuals point at the skill instead of
restating the naming rules; Ian's brand rule now follows the owner's later decision (no brand in a
chapter name, #5241).

### CREATE

- [x] `skills/obsidian-mine-audit/audit-mine.ps1`: read-only; `-Name`, `-Path` and `-Folder` modes; name,
      shape, wiki, colour checks and a research/colour-link hint; exit 0 clean, 2 findings, 1 refused
- [x] `skills/obsidian-mine-audit/SKILL.md`: settings table, the run, the judgement rubric, the
      no-exception rule
- [x] Ian's and Quinn's manuals point at the skill; `settings-lookup.md` lists it

### TEST

- [x] `scripts/tests/obsidian-mine-audit.tests.ps1` (38 asserts, green), registered in `suite-groups.json`
- [x] `check-plugin-integrity.ps1`: 0 errors (skill descriptions now at 9972 of 10000 characters)

### DEPLOY: feat/5333-obsidian-mine-audit

A life hub's own-life folder gets one owner for its chapter rules: the new `obsidian-mine-audit` skill
checks a proposed name, a written page or the whole folder for the prefix, a date, a replaceable word,
exactly one need, the page shape and contents, a Wiki link, and tension with colour. It reports, never
writes, and never grants an exception: a page that cannot meet a rule goes to the owner as a decision.

**Score:** 3

#### What makes this deploy extra special

A writer in the Mine folder can now check a chapter before calling it done, instead of the owner
pointing out the same misses after the session reported the folder finished.

**Score:** 3

#### Pull Request

A lifehub obsidian-mine-audit skill owns every rule of the Mine folder

