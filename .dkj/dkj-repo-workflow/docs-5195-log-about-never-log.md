## docs/5195-log-about-never-log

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

- [x] Ian's manual: new rule *A log is never the subject of a log* (#5195); the solution note, the addition after a log, the immutability rule and the trail-line rule now link the earlier log in the body with the same subject in `About`
- [x] The Logbook Stop hook prompt (`hooks/hooks.json`): a solution note's `About` links the problem note's subject, its body links the problem note
- [x] The skills that repeat the correction rule (`inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `tasks-to-dossier`, `agenda-sync/hub-findings.md`) read the same

### TEST

- [x] `grep` for `links the problem note` and `first in \`About\`` over the plugin: no remaining instance; `hooks.json` still parses as JSON. The gates run in `ship-pr`.

### DEPLOY: docs/5195-log-about-never-log

A Logbook note's `About` now lists only the subject it is about, never another log: a solution, correction or follow-up links the earlier log in its body and carries the same subject in `About`, so both logs show up under that subject's `## Log` trail. Ian's manual states it as *A log is never the subject of a log*, and the Logbook Stop hook and the skills that write a follow-up log (`inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `tasks-to-dossier`) follow it ([Ian's manual](../../plugins/dkj-specialists/dkj-specialists-lifehub/manuals/specialist-04-03-manual.md), [#5195](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5195)).

**Score:** 2

#### What makes this deploy extra special

A hub owner's follow-up logs no longer drop out of a subject's trail by hanging on the earlier log instead.

**Score:** 2

#### Pull Request

lifehub: a log never links another log in About

