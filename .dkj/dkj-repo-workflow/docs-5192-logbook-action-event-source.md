## docs/5192-logbook-action-event-source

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

Inbound #5192: a consumer life hub's Logbook schema gained `Action` and `Event source`. The writers of
Logbook notes fill both from the schema's own choice lists. The follow-up comment (Origin says *how*,
a skill writes its own name) already held in Ian's manual; only its heading said *who*.

### CREATE

- [x] Ian's manual: a new bullet, *An Update names its action and its event source*, beside origin and location; the origin bullet's heading now says *how it was written*.
- [x] `inbox-sweep`, `inbox-sync`, `obsidian-issues-sweep`, `tasks-to-dossier` and `log-mental-block` fill both properties where the schema names them, from its choice list, and leave one empty where no value fits.

### TEST

- [x] Doc-only change; the gates run in `ship-pr`. `vault-check` already checks choice lists from the schema, so no script changes.

### DEPLOY: docs/5192-logbook-action-event-source

The life hub's Logbook writers (Ian, `inbox-sweep`, `inbox-sync`, `obsidian-issues-sweep`,
`tasks-to-dossier`, `log-mental-block`) now fill the `Action` and `Event source` properties where a
hub's Logbook schema names them, each from that schema's own choice list (#5192).

**Score:** 3

#### What makes this deploy extra special

A hub owner who added the two fields sees them filled in every new log a skill writes, instead of empty.

**Score:** 3

#### Pull Request

Logbook notes carry Action and Event source
