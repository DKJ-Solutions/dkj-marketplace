## feat/5204-quest-type-story-kind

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

Inbound #5204: a flat-hub quest's `Type` is a story kind from the vault's Quests schema, chosen as a
ladder, not the folder name; plus the general rule that a core field must discriminate within a folder.

### CREATE

- [x] Quinn's manual (04-35): flat-variant bullet *A quest's `Type` is its story kind*, pointing at the Quests schema for the list.
- [x] Ian's manual (04-03): the quest-placement sentence names the story-kind `Type`; new bullet *A core field must still tell the notes of a folder apart*.

### TEST

- [x] Docs only: no script or skill reads a quest's `Type`; the gates in `ship-pr` cover links and integrity.

### DEPLOY: feat/5204-quest-type-story-kind

In a flat life hub, a quest's `Type` is now its story kind, chosen top to bottom from the short list in
the vault's Quests schema (`<Quests>/_rules.md`, first fit wins), never `Quest` on every quest. Ian's
manual adds the general rule behind it: a core field filled on every note must still tell a folder's
notes apart, or it is left out of that folder's schema
([Quinn's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-35-manual.md),
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md),
[#5204](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5204)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's quest list can now be sorted and filtered by what kind of story each quest is.

**Score:** 2

#### Pull Request

Quinn/Ian: a quest's Type is a story kind from the vault's Quests schema

