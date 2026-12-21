## docs/5354-quest-subagent-why-how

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

Small-change lane (#4553): one sentence in one subagent definition, no guardrail or script touched.

### CREATE

- [x] Drop `Why` and `How` from the flat-shape quest sentence in Quinn's subagent definition

### TEST

- [x] Read against Quinn's and Ian's manuals and the vault schema: each says the page carries no `Why`
  or `How` property (#5322), and the subagent definition now says the same

### DEPLOY: docs/5354-quest-subagent-why-how

Quinn's subagent definition
([`specialist-04-35-subagent.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/subagents/specialist-04-35-subagent.md))
no longer says to write `Why` and `How` on a flat hub's subject page. #5322 removed those properties, and the
manuals already say so. The definition loads before the manual, so Quinn read the old instruction first (#5354).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the fix itself.

**Score:** N/A

#### Pull Request

Quinn's subagent def no longer puts Why and How on the subject page
