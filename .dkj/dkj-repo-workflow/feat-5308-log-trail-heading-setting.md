## feat/5308-log-trail-heading-setting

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

Inbound #5308: the heading above a note's log trail is spelled out as `## Log` in every lifehub writer
(#5175), and a consumer hub now wants `## Logbook` -- the third name in ten days, each costing a release.
Make it a hub setting, read like the other names a hub chooses, with `## Log` as the default.

### CREATE

- [x] Ian's manual (04-03), *A log leaves a trail line in its subject*: the **trail heading** is the hub's, from the Logbook's schema file or settings, `## Log` by default; readers accept it plus `## Log`, `## Logbook`, `## Bewerkingsgeschiedenis`, and a writer that finds one of those adds its line there instead of a second heading; the other `## Log` mentions in the manual now say "trail heading"
- [x] writers name the trail heading (`## Log` by default): `agenda-sync/hub-findings.md`, `inbox-sweep`, `inbox-sync`, `log-mental-block`, `obsidian-issues-sweep`, `obsidian-issues-sweep-decisions`, `tasks-to-dossier`
- [x] `specialist-shared/hub-issues-tracker.md`, and the seven subagent defs regenerated from it with `build-agent-defs.ps1`
- [x] `dossier-audit`: its `-LogbookHeading` setting is the hub's trail heading, passed first with the older names after it (the script already took the list)

### TEST

- [x] no `## Log` left in `plugins/dkj-specialists` that presents the name as fixed (grep: only the manual's own default and older-name list)
- [x] review: Sebastian clean, his two low advisories applied (the configured name is literal data, falling back to `## Log` when malformed; the heading match is exact); Ravi clean (the shared block matches all seven defs, and the skills point to the manual); Edith's copy fixes applied (the doubled parentheses, the two "logbook" wordings in `obsidian-issues-sweep`, "every known name" instead of "older", and the `-LogbookHeading` wording in `dossier-audit`); her manual:474 hit is a different subject (#4867), and the `dossier-audit` script is unchanged, so no new test

### DEPLOY: feat/5308-log-trail-heading-setting

The heading above a note's log trail is now a hub setting: the lifehub writers (Ian and the skills that
write Logbook entries) write the name the hub's Logbook schema file or settings give, `## Log` by default,
instead of a fixed `## Log`. Readers accept that name plus the older `## Log`, `## Logbook` and
`## Bewerkingsgeschiedenis`, and a writer that finds one of those in a note adds its line there rather than
starting a second heading. A hub that names nothing keeps `## Log`.

**Score:** 3

#### What makes this deploy extra special

A hub can rename its trail heading in its own settings without waiting for a plugin release, and a hub
already on `## Logbook` no longer risks a plugin writer adding a second `## Log` heading beside it.

**Score:** 3

#### Pull Request

lifehub: the log-trail heading is a hub setting, ## Log by default

