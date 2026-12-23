## feat/5387-close-tasks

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

#5387: rename the skill to the suggested `close-tasks`, with the old name still working for the settings
file and the carrier value. `dossier-audit` and `dossier-wordcount` stay as they are (out of scope there).

### CREATE

- [x] Skill folder, name, description and heading; every reference in Ian's manual and four other pages
- [x] `settings-lookup.md`: a settings file or page under the old name is still read
- [x] Three links in the release history repointed at the new folder; their text is unchanged
- [x] The carrier value: `close-tasks`, or the old value where a hub's choice list holds only that one

### TEST

- [x] Searched the tree: `tasks-to-dossier` is left only where the old name is meant, and in release history
- [x] Links to the skill folder point at `close-tasks`; the integrity gate checks them at the PR

### DEPLOY: feat/5387-close-tasks

The life hub skill `tasks-to-dossier` is now called `close-tasks` (#5387). What it does is unchanged: it
closes finished task cards, with a completion date and a log note, or a dossier line under the container
tree. A settings file under the old name is still read.

**Score:** 2

#### What makes this deploy extra special

**You must act if a scheduled task runs this skill**: change `tasks-to-dossier` to `close-tasks` in that
task on every computer, or the daily run stops. Nothing else is required. The settings file keeps
working under its old name, existing logs keep the carrier `tasks-to-dossier`, and a hub whose carrier
is a choice list can add `close-tasks` when it likes.

**Score:** 5

#### Pull Request

tasks-to-dossier is now close-tasks

