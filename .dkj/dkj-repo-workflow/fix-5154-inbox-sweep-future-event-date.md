## fix/5154-inbox-sweep-future-event-date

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

Inbound #5154: `inbox-sweep` told an Update for an announced event to take that event's start as its
event datetime, so a future appointment landed at the top of the Log table. Verified the reason: the
rule is in the skill, step 3.3, and nowhere else.

### CREATE

- [x] `inbox-sweep` step 3.3: a mail announcing something still to come is recorded at the mail's time; the announced date goes in the Agenda and the text.
- [x] Ian's manual: an Update's event datetime is never later than its received property.

### TEST

- [x] Doc-only change; the gates run through `ship-pr`.

### DEPLOY: fix/5154-inbox-sweep-future-event-date

[`inbox-sweep`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/inbox-sweep/SKILL.md) no
longer dates a Logbook Update at the appointment a mail announces: the Update carries the mail's time,
the announced date goes in the Agenda row and the text, and
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
now says an Update's event datetime is never later than its received property (#5154).

A future-dated Logbook note sat at the top of the Log table, filed in next year's folder, above
everything that had actually happened. A life-hub owner sees the log stay in real order.

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix: it changes one dating rule in one skill and its manual line.

**Score:** N/A

#### Pull Request

inbox-sweep: a Logbook note's Event date is never a future announced date

