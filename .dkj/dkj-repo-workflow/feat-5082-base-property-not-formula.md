## feat/5082-base-property-not-formula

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

Inbound #5082, checked before building: no page of `dkj-specialists-lifehub` mentions a `.base`
formula at all, so the preference is nowhere written. One new rule in Ian's manual (04-03), beside
*A database under a parent schema is written to it*, the nearest rule on `.base` and schema properties.

### CREATE

- [x] Ian's manual: a new hard-rule bullet. A view groups, sorts and shows by a property on the notes, and
  a formula stays only for a value that is truly derived and never set by hand.

### TEST

- [x] The rule carries its issue number and no repo or person name (check 47). The gates run through
  `ship-pr`.

### DEPLOY: feat/5082-base-property-not-formula

Ian, the life hub's information architect, now fills a property on the notes when a vault view
(`.base`) needs a value to group, sort or show by. He no longer computes that value with a formula
inside the view. A property can be seen and corrected on the note, moves with it, and `vault-check`
holds it to the schema's value list. A formula stays only for a value that is truly derived, such as a
count or a date difference. The rule is in
[Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md)
(#5082).

**Score:** 2

#### What makes this deploy extra special

A hub owner who asks for a groupable view gets a property they can correct on the note itself,
not a classification hidden inside one view, and needs no hub-local rule to get it.

**Score:** 2

#### Pull Request

dkj-specialists-lifehub: a .base view groups, sorts and shows by a note property, not a formula
