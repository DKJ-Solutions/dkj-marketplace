## feat/5257-quest-on-subject-page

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

The parking comment estimated ~250 mentions across 25 files; measured, most were "request" and
"question". The flat-hub quest model sits in Ian's and Quinn's manuals, Quinn's subagent and three
skills. `check-links.ps1` holds no quest logic, so its step falls away. The container-tree (book) uses
of `Tension`/`Fulfilled` are a different model and stay.

### CREATE

- [x] Ian's manual: new bullet *A quest is the state of its subject page* (Tension 1-8, Colour, Why/How/Tasks; no quest note); the naming, merge, wanting and no-`Status` passages follow; the colour property is `Colour`
- [x] Quinn's manual and subagent: a quest is designed on the subject page; reopening raises Tension above 4 again; the quest-note and story-kind bullets go
- [x] `tasks-to-dossier`: never writes Tension or Colour; reports subject pages at `tension-5`+ with no open task left
- [x] `inbox-sync` and `agenda-sync`: a new card or row gets `Colour: []`; a card on a route copies the subject page's `Colour`

### TEST

- [x] No live text in the lifehub plugin still places a quest as a note of its own or names `Tension` as the plans-side colour property

### DEPLOY: feat/5257-quest-on-subject-page

In a flat life hub, a quest is no longer a note of its own: it is the state of its subject page.
`Tension` (`tension-1` to `tension-8`) says whether the subject asks something of the owner (5 and up)
or is at rest (4 and below), `Colour` holds its colour, and `Why`, `How` and `Tasks` carry the route.
Reopening a quest raises Tension again and keeps the earlier round in the page's history. On tasks and
events the colour property is now `Colour`. `tasks-to-dossier` never changes Tension or Colour and
reports subject pages at tension 5 or higher with no open task left.

**Score:** 4

#### What makes this deploy extra special

One page per subject: a quest that comes back keeps its first outcome.

**Score:** 3

#### Pull Request

Lifehub: a quest is the state of its subject page (Tension 1-8, Colour)
