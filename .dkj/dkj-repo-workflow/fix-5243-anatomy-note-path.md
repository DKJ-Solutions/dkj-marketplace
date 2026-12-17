## fix/5243-anatomy-note-path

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

Inbound #5243: the anatomy note moved in the lifehub vault from `dave/Dossiers/` to the vault's machine folder
`claude/plugins/`. Verified on this machine: the old path is gone, the new one exists. Point the page at the
new path through one constant that both the path and the footer read. The issue's optional half (a seam in the
lifehub repo instead of a path here) is not built: the page reads a vault, not the lifehub checkout, so a seam
there would need that checkout on every machine that serves Admin.

### CREATE

- [x] `scripts/lib/dev-pages-lib.ps1`: `$script:SpecialistAnatomyNoteRel` = `claude/plugins/Specialist-anatomie.md`, read by `Get-SpecialistAnatomyNotePath` and by the page footer.
- [x] `scripts/tests/dev-pages.tests.ps1`: the two path asserts follow the move, and a new assert pins the footer to the same path.

### TEST

- [x] The running product server renders `/plugins/dkj-specialists/anatomy` from the real vault note (its four `##` sections) with the new footer path, where it showed the "could not be read" warning before.
- [x] The suite runs in `ship-pr`'s gate.

### DEPLOY: fix/5243-anatomy-note-path

The Specialist-anatomie page under Plugins > dkj-specialists read its vault note at `dave/Dossiers/`, a folder
the lifehub vault no longer has, so it showed "could not be read" on every machine. It now reads
`claude/plugins/Specialist-anatomie.md`, and its footer names that same path from one constant.

**Score:** 2

#### What makes this deploy extra special

A page that only ever showed a warning shows its text again.

**Score:** 2

#### Pull Request

Specialist anatomy page reads a vault path that no longer exists

