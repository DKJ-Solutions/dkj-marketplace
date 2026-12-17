## docs/5256-owner-layer-first-person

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

### CREATE

- [x] Ian's manual: a page in the owner's own layer is named *My <topic>* in the hub's language, always, with no *<Owner> as/and* variants; *My relationship with <name>*, *My in-laws*; every example and the people-chapter passages follow
- [x] Ian's manual: the layer's folder name is the hub's (`Subjects` or `Mine`), read from its settings or rules; the one hard-coded `Subjects/Self/...` path now reads `<owner's layer>/Self/...`
- [x] Quinn's manual: the quest's example chapter reads "My X"

### TEST

- [x] No `<Owner>'s` page-name example is left in the lifehub plugin; the one `<Owner>` left names the dropped variants

### DEPLOY: docs/5256-owner-layer-first-person

In a life hub, a page in the owner's own layer is now named in the first person, in the hub's language:
*My <topic>* (*Mijn <topic>* in a Dutch hub), always, instead of *<Owner>'s <topic>*; a relation with a
person is *My relationship with <name>*. The layer's folder name is read from the hub's settings or rules,
no longer hard-coded as Subjects. The old name stays as an alias.

**Score:** 3

#### What makes this deploy extra special

The owner reads their own layer as their own chapters.

**Score:** 2

#### Pull Request

A page in the owner's own layer is named in the first person: My <topic>

