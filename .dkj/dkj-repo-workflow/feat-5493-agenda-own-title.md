## feat/5493-agenda-own-title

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

A hub whose notes all start with *Mijn* could not do the same for its calendar rows, because `agenda-sync`
renames a row back to the Google title on every run (#5493). Add an optional mode that keeps both titles,
on a page of its own, so a hub without it loads two short mentions and nothing more.

### CREATE

- [x] `agenda-sync/own-title.md`: the settings (Google title property, topic, date-and-time display, birthday reminder rows), what the sync compares, how a title is formed, and how matching and the duplicate signal read the Google title.
- [x] `agenda-sync/SKILL.md`: the setting in step 0, and pointers in steps 2 and 4.
- [x] `inbox-sweep` and `agenda`: a row they add follows the same page.
- [x] Ian's manual: the naming rule for calendar rows, with the owner's naming details from the issue's comments.

### TEST

- [x] The issue and its six comments are each covered; copy edit by Edith, whose four findings are in (the noun per kind, the birthday rows, the birthday value).
- [~] No run against a live calendar: the instructions are text, and the hub that asked runs them first.

### DEPLOY: feat/5493-agenda-own-title

`agenda-sync` can keep the hub's own title on a calendar row, with the Google title literally beside it.

**Score:** 2

#### What makes this deploy extra special

A life hub can name a **Google title property** in **Instellingen agenda-sync**. Its calendar rows then
carry the hub's own title (*Mijn afspraak bij de tandarts*), and the sync compares the property with
Google, so it no longer renames the row back. Optional beside it: a short topic that links to the note the
event is about, one property that shows date and time together, and a birthday reminder row per person
that never goes to Google. The sync never changes or criticises a Google title. A hub that names nothing
sees no change, and one that bridged this in its settings can drop the bridge.

**Score:** 3

#### Pull Request

agenda-sync can keep the hub's own event title beside the Google title
