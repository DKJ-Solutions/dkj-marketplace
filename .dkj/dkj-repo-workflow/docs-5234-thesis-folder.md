## docs/5234-thesis-folder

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

Small-change lane: manual passages only. Cites *A lemma carries no date*, which lands with #5233 (PR #5237).

### CREATE

- [x] Ian's manual: a `Thesis` page lives in the hub's own theses folder, the decision question asks for the form first, naming, aliases, `Parent`/`Children` to the lemma
- [x] Ian's manual: the flat-leaf sentence on `Parent`/`Children` names the thesis relation too, so the two passages agree
- [x] Auden's manual: a thesis goes to the theses folder; what Auden hands over for its name, aliases and `Parent`

### TEST

- [x] Doc-only change; the gates run in ship-pr.

### DEPLOY: docs/5234-thesis-folder

In a flat life hub a `Thesis` page now lives in a subjects folder of its own (`Theses` by default,
named in the hub's subjects rules), apart from the wiki pages (#5234). The subjects decision question
asks for the form first, by content rather than name; a thesis is named after what was researched,
never with a date, keeps its research question in its aliases, and points at its lemma through
`Parent`. Ian's and Auden's manuals carry it.
**Score:** 2

#### What makes this deploy extra special

A life-hub user who keeps research reports among the subjects gets them in their own folder, named
and linked to the subject page they are about, the next time a report is placed.
**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a Thesis page lives in its own Subjects folder, Theses

