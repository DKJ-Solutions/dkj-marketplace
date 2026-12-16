## feat/5210-optional-wie-column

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

Inbound #5210: a life hub whose Agenda carries the person field (#4820) finds Wie redundant. Make Wie
optional through a settings line, as the recurrence, type and colour properties already are.

### CREATE

- [x] `agenda-sync`: an optional **no Wie** settings line (step 0), needing the person field; the
  column list, the row-creation rule and the never-overwrite list name Wie only where the hub has one.
- [x] `agenda`: with no Wie, a row whose person field is empty is about the owner, not looked up by
  Wie; a new row writes Wie only where the hub has one.

### TEST

Doc-only change to two skill pages; the gates prove links and structure. Read back: every Wie mention
in both pages is either conditioned on the hub having one or sits in the fallback path that only runs
without the no-Wie line.

### DEPLOY: feat/5210-optional-wie-column

`agenda-sync` and `agenda` let a life hub drop the Wie column (#5210). A hub whose Agenda links the
person in the person field (#4820) can say in **Instellingen agenda-sync** that it keeps no Wie: the
sync then writes none, and `agenda` treats a row with an empty person field as the owner's instead of
looking it up by Wie. Without that line nothing changes.

**Score:** 2

#### What makes this deploy extra special

A hub that already dropped Wie and bridged it in its own settings can remove that bridge once it takes
this release.

**Score:** 2

#### Pull Request

agenda-sync, agenda: let a hub drop the Wie column once the person field carries it

