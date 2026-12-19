## feat/5322-chapter-notes-drop-properties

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

Inbound #5322 from a life hub: pages in the owner's chapter layer drop `Area`, `Kind`, `Form`,
`Summary`, `Why`, `How`, `Parent`, `Links (strong)` and `Links (weak)`; only a group page keeps
`Children`, and links between chapters live under *See also*. The script side (check-links' orphan
check reads only the link properties) is filed as #5324.

### CREATE

- [x] Ian's manual: the chapter-layer property rule, the wanting in the body and `Tasks`, the group-only `Children`, no Summary refresh on a chapter page, *See also* as the only chapter link, no `Form`/`Kind`/`Area` there, a thesis linked under *See also*
- [x] Onyx's manual: chapter-layer links are body wikilinks under *See also*, not properties
- [x] Quinn's manual and `agenda-sync/vault-schema.md` brought into line

### TEST

- [x] Diff read against the issue: every listed property is covered for the chapter layer, and other folders keep their `Links` and `Summary`

### DEPLOY: feat/5322-chapter-notes-drop-properties

A life hub's chapter pages (the owner's own layer) are now written without `Area`, `Kind`, `Form`,
`Summary`, `Why`, `How`, `Parent` or the strong and weak link properties: Ian and Onyx put the links
between chapters as wikilinks under *See also*, only a group page keeps `Children`, and a new log entry
no longer refreshes a chapter's Summary. Other folders keep their own link and Summary properties. A hub
whose schema file held this rule can point it back at the plugin.

**Score:** 3

#### What makes this deploy extra special

A chapter page loses nine properties that repeated what its body and tasks already say.

**Score:** 2

#### Pull Request

lifehub: chapter pages drop Area, Kind, Form, Summary, Why, How, Parent and the Links properties

