## docs/5065-dossier-page-subtitle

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

Carry the owner's decision from #5065: the one-line `Subtitle` of a folder note (#4852) extends to
every dossier page, with #4868's rule that the `Summary` never opens with it. Ian's manual carries the
rule; `vault-schema.md`, which every writer of a vault page reads, gets a pointer so a skill that creates
a page follows it too.

### CREATE

- [x] Ian's manual: new rule *Every dossier page carries a one-line `Subtitle` too*, directly after #4868's rule
- [x] `agenda-sync/vault-schema.md`: one paragraph beside the other base-field rules, linking to the manual

### TEST

- [x] Doc-only change; the plugin-integrity gate (links, check 47 provenance) runs in ship-pr

### DEPLOY: docs/5065-dossier-page-subtitle

Ian now writes a one-line `Subtitle` directly above the `Summary` of every dossier page he creates, not
only on folder notes, and keeps it in step when the page's name or subject changes; the `Summary` still
never opens with it. The vault schema reference names the rule, so any writer that creates a page
follows it (#5065).

**Score:** 2

#### What makes this deploy extra special

Nothing beyond the rule itself; a hub that carried this in its own schema can shrink it back to a reference.

**Score:** 1

#### Pull Request

Ian gives every dossier page a one-line Subtitle, not only folder notes

