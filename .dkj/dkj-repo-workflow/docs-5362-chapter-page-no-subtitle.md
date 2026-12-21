## docs/5362-chapter-page-no-subtitle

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

Inbound #5362: the `Subtitle` rule for dossier pages takes the folder-note test of #5214 (only where
something shows it), and a chapter-layer page carries none.

### CREATE

- [x] Ian's manual: the dossier-page `Subtitle` bullet narrowed, and `Subtitle` added to the chapter-layer list
- [x] `vault-schema.md`: the same rule, and `Subtitle` in the chapter-layer list

### TEST

- [x] no other page in the tree still requires a `Subtitle` on every dossier page (grep)

### DEPLOY: docs/5362-chapter-page-no-subtitle

Ian's [manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md) and
[`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md)
no longer ask for a `Subtitle` on every dossier page (#5362). A page carries one only where a view or the
page above shows it, the test folder notes already had (#5214), and a page in the owner's chapter layer carries
none.

**Score:** 2

#### What makes this deploy extra special

A life hub's owner no longer sees Ian or another writer add a `Subtitle` back to each new chapter page that
nothing displays, so the hub's own schema and the plugin stop disagreeing.

**Score:** 2

#### Pull Request

A chapter-layer page carries no Subtitle

