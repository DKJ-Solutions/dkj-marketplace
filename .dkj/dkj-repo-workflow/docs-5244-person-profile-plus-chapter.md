## docs/5244-person-profile-plus-chapter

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

Inbound #5244: a life-hub owner split each person into a profile in the knowledge layer and a chapter of
the owner's biography in Subjects. Replace the one-place rule of #4755/#4819 in Ian's manual.

### CREATE

- [x] Ian's manual: the person rule, the gift view and its no-store fallback, the aliases line, the empty-dossier carve-out, "People are their own store" with its ring rule, and the Update's `About` link now speak of a profile plus a relationship chapter (#5244).
- [~] Onyx's manual and the agenda, agenda-sync and inbox-sweep skills: read, and left as they are; they name the People store page, which the profile still is.

### TEST

- [x] The gates run in `ship-pr`.

### DEPLOY: docs/5244-person-profile-plus-chapter

In a life hub, a person now has a profile in the knowledge layer with only what holds without the owner,
and their meaning to the owner (ring, contact, how they met, gifts, quotes) lives in a chapter of the
owner's biography in Subjects, such as *<Owner>'s friends*, with a table of the people in it. Ian's manual
replaces the one-place rule of #4755 and #4819 with this split.

**Score:** 3

#### What makes this deploy extra special

A hub's file names now tell which layer a person's note belongs to.

**Score:** 2

#### Pull Request

A person is a profile in the knowledge layer plus a biography chapter in the owner's layer

