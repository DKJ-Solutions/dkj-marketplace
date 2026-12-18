## feat/5279-birthday-profile-property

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

Inbound #5279: a hub may keep a birthday as a month-and-day property on the person's profile (it holds
without the owner, #5244) instead of as an Agenda row. Every part is gated on a new optional setting, so a
hub without it sees no change.

### CREATE

- [x] `agenda-sync` SKILL.md: step 0 names the optional birthday property on the People store. A
      `BIRTHDAY` event or yearly birthday series creates no row; it fills an empty profile property,
      reports a differing one, and skips a person without a profile. The owner's own birthday may stay a
      row. The type test asks "what in this is the owner's?" before "does it happen even if the owner
      does nothing?". The Google duplicate check counts a profile-held birthday as present.
- [x] `agenda` SKILL.md: reads the property next to the rows (yearly, profile as the person, gift steps
      included, no age without a year, 21-day lead time); writes a new birthday to the profile; an
      accepted action's card links the profile, and the duplicate check looks at that link.
- [x] Ian's manual: the profile may hold the birthday as a property; a birthday alone still creates no
      profile, and agenda-sync skips one for a person without a profile.

### TEST

- [x] Docs and skill text only; read the diff against the issue's four asks and the gating on the setting.

### DEPLOY: feat/5279-birthday-profile-property

In a life hub whose `agenda-sync` settings name a birthday property on the People store, a birthday
lives on the person's profile as month and day instead of as an Agenda row. `agenda-sync` fills an empty
property, reports a differing one and skips a person without a profile. `agenda` reads the property
next to the rows for its 8-week walk and gift steps, and writes a new birthday to the profile. The type
test now asks what in an event is the owner's before asking whether it happens anyway. Hubs without the
setting are unchanged.

**Score:** 2

#### What makes this deploy extra special

A birthday is kept once, on the person, rather than as a calendar row beside their profile.

**Score:** 2

#### Pull Request

agenda-sync, agenda: birthdays as a profile property

