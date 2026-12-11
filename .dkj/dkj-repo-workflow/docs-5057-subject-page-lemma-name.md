## docs/5057-subject-page-lemma-name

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

Inbound #5057 from a consuming life hub: in a flat hub, a subject page is named as a lemma, a
title-style name belongs on the plans side, and (follow-up comment) the wanting moves to the quest, and a
subject past the split threshold becomes a main page with sub-pages. The hub-specific parts of the
follow-up (its Stories/Facts split collapsing, its own base schema's name) stay in that hub.

### CREATE

- [x] Ian's manual, the flat-shape bullet: a subject page is named as a lemma; title-style names live
  on the plans side; an existing lemma merges the pages; the wanting lives on the quest; a subject past
  the split threshold gets a main page with sub-pages (`Parent`/`Children` keep meaning there only).
- [x] Ian's manual: the flat placement line for a quest, and the People view no longer named `Stories`.
- [x] Quinn's manual and subagent def: in a flat hub a quest is a plans-side note with the title-style
  name, linking its lemma-named subject page; its own `Tasks` list is the route; its outcome closes it.
- [x] `dossier-audit`'s usage example no longer points at a `Stories` folder.

### TEST

- [x] Read back every changed passage; grepped the lifehub plugin for remaining "quest is a story" and
  "story's `Tasks`" wording (none left) and checked that no flat-shape skill writes `Tasks` on a subject
  page (`tasks-to-dossier` writes only the completion date, the move and the trail line).

### DEPLOY: docs/5057-subject-page-lemma-name

In a hub that declares the flat shape, Ian now names a subject page as a lemma (the subject itself, no
sentence or verb), merges a story into the page when that lemma already exists, and splits a subject
past the split threshold into a main page with sub-pages; Quinn's quest is a note of its own on the plans
side, carrying the title-style name, the why, the how and its route in its own `Tasks` (#5057).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself.

**Score:** 1

#### Pull Request

A page in Subjects is named as a lemma; a title-style name belongs in Plans

