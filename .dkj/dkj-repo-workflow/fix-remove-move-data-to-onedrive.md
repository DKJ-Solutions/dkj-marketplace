## fix/remove-move-data-to-onedrive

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

`move-data-to-onedrive` became `move-data-to-cloud` in #4571, and the old name stayed as a stub "for one
release". It is still in the tree at v8.22.0. The owner asked for its removal after a usage inventory found
no recorded use of it on the owner's machine.

### CREATE

- [x] Remove `skills/move-data-to-onedrive/` from the developers team; it held only the stub `SKILL.md`.
- [x] Correct the developers team's `plugin.json` description, which still named OneDrive as the only destination.

### TEST

- [x] Search the tree for the old name: what is left is release history and the rename note in `move-data-to-cloud`.
- [x] Parse the edited `plugin.json` as JSON.

### DEPLOY: fix/remove-move-data-to-onedrive

The `move-data-to-onedrive` skill is gone. It was the former name of `move-data-to-cloud`, kept as a pointer
for one release after the rename in #4571, and it outstayed that by many. The developers team's plugin
description now says "a synced cloud folder" where it still named OneDrive alone.

**Score:** 1

#### What makes this deploy extra special

Typing `/move-data-to-onedrive` no longer works. Use `/move-data-to-cloud`, which does the same for OneDrive
and for any other synced folder.

**Score:** 2

#### Pull Request

Remove the expired move-data-to-onedrive alias skill

