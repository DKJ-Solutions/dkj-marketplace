## feat/5428-sibling-folder-icons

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

Inbound #5428: a consumer vault mixed folders with and without an icon among siblings in four places,
and no rule said how icons go together. The rule goes in Ian's hard rules, beside his naming rules, and
names every writer that creates a folder, so a skill that makes one follows it without its own copy.

### CREATE

- [x] Ian's manual (`specialist-04-03-manual.md`): sibling folders either all have an icon or none,
  matched by whoever adds a folder (Ian, a `vault-move` that creates its destination, a grouping
  writer); the Iconize settings file named.
- [x] The vault root excepted (the owner's addition on #5428): its own folders may mix.

### TEST

- [x] Doc-only change; no script or suite touched. The gates run in `ship-pr`.

### DEPLOY: feat/5428-sibling-folder-icons

Ian's manual now says that sibling folders in a vault either all have an icon or none have one, the
vault root's own folders excepted.

**Score:** 2

#### What makes this deploy extra special

When a session adds a folder beside others in your vault, it now matches their icons. If the others
have an icon, so does the new one, and if they have none, the new one gets none. No folder stands out
as if it mattered more. The folders directly in the vault root may still mix.

**Score:** 2

#### Pull Request

lifehub: sibling folders all have an icon or none

