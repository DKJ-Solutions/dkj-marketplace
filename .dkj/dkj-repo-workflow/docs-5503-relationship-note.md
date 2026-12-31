## docs/5503-relationship-note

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

Issue #5503: a consumer's owner keeps one note per relationship, which Ian's one-profile rule did not allow.

### CREATE

- [x] Add the relationship note to *A person has one profile* in Ian's manual, for hubs that have such a folder
- [x] Bound it against the group chapter, the profile and a dossier about one story

### TEST

- [x] Read the other person rules in the manual against it: the gifts section, the ring and the table stay with the chapter

### DEPLOY: docs/5503-relationship-note

Ian's manual allows one note per relationship beside the group chapter, where a hub has a folder for them.

**Score:** 1

#### What makes this deploy extra special

A life hub can keep the story of one friendship in a note of its own (*My relationship with Anna*) instead of
inside a long chapter about all friends. Ian then knows what goes where: the person in the profile, the story
in the note, the comparison in the chapter. A hub without such a folder changes nothing.

**Score:** 2

#### Pull Request

A life hub may keep one note per relationship beside the group chapter
