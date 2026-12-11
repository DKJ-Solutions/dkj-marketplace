## feat/5077-subject-note-timestamps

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

Inbound #5077: a life hub can declare a creation and a last-edit datetime property on its subject notes,
kept current by an Obsidian plugin that sees only edits made inside Obsidian, so a session or skill
writing on disk leaves them stale. The shared vault-writing guidance is
`skills/agenda-sync/vault-schema.md`, which every writing lifehub skill already reads (twelve skills
link it), so the rule goes there once, with one line in Ian's manual. The issue's side note (a line in
the setup notes the plugin keeps for vault plugins) has no home: the lifehub plugin keeps no such notes,
so nothing is added for it.

### CREATE

- [x] `vault-schema.md`, "What a writer does with it": where the schema declares the two times, a new
  note gets both at the real clock time, a changed note gets only its last-edit time, and the creation
  time is never touched.
- [x] Ian's manual (#04-03), beside the schema-reading rule: he sets them himself, by that page.

### TEST

- [x] Read back: the rule is conditional on the schema declaring the fields, names them only as an
  example, and carries no hub content.

### DEPLOY: feat/5077-subject-note-timestamps

A life hub whose schema declares a creation and a last-edit time on its notes now has them kept by
every lifehub writer, not only by Obsidian. The shared vault-writing page
([`vault-schema.md`](../../plugins/dkj-specialists/dkj-specialists-lifehub/skills/agenda-sync/vault-schema.md))
says a new note gets both at the real clock time and a changed note gets only its last-edit time, and
Ian's manual points to it. An editor plugin never sees a write made on disk, so until now a note a skill
wrote kept stale times (#5077).

**Score:** 2

#### What makes this deploy extra special

A hub that tracks note times sees them stay correct after a skill or Ian writes a note, without a
hub-local rule to say so.

**Score:** 2

#### Pull Request

A vault writer sets a subject note's creation and modification times itself

