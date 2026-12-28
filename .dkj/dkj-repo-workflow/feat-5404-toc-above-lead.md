## feat/5404-toc-above-lead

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

Inbound #5404 (the owner of a consumer hub, 2026-12-25): a note's table of contents comes directly under
the h1, and the lead after it. Verified on pickup: Ian's manual placed it after the lead (layout step 3,
and the #5017 rule), and `audit-mine.ps1` took the first line under the h1 as the lead, so a chapter in
the new order read as *has no lead paragraph under the h1*.

### CREATE

- [x] Ian's manual: the dossier layout reads h1, table of contents, lead; the #5017 rule reads *directly
  under the h1, before any text*, for every form, so the `Thesis` exception is folded into it.
- [x] `audit-mine.ps1`: finds the contents callout first and reads the lead as the first paragraph after
  it (under the h1 where there is none); text between the h1 and the callout is a finding, still judged as
  the lead; the below-the-first-section message says *directly under the h1*.
- [x] `obsidian-mine-audit/SKILL.md` and the script's help describe the new order.

### TEST

- [x] `obsidian-mine-audit.tests.ps1`: the clean fixture chapter moves to the new order, plus three
  fixtures: the old order (one finding, no lead finding), a page without contents (no shape finding), and
  a page with only its callout (*no lead paragraph under the 'Contents' callout*). 93 passed, 0 failed.

### DEPLOY: feat/5404-toc-above-lead

In a life hub, a note's table of contents now stands directly under its title, and the short lead paragraph
follows it. Ian writes new and edited notes in that order, and `obsidian-mine-audit` no longer reports a
chapter in that order as having no lead. A note without a table of contents keeps its lead directly under
the title.

**Score:** 3

#### What makes this deploy extra special

A chapter that still has its lead above the table of contents is now reported by `obsidian-mine-audit`
(*has text between the h1 and the 'Contents' callout*). Move the callout up to fix it; existing notes move
along when they are next edited.

**Score:** 2

#### Pull Request

Table of contents directly under the h1, above the lead

