## feat/5392-chapter-links-in-prose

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

Issue #5392: a page in a life hub's chapter layer has no *See also* section; its links stand in the
sentence where they play. Wiki pages and research reports keep the section. All five places the issue
names still said otherwise on `main`.

### CREATE

- [x] Manuals 04-03 and 04-04, the 04-04 subagent, `vault-schema.md` and `dossier-audit`: the links of a
  chapter are wikilinks in its prose
- [x] `obsidian-mine-audit`: `-SeeAlsoHeading` now reports the section instead of requiring it; the log
  trail is checked as the last section on its own
- [x] `vault-check`: `-BodyLinkFolder` and `-LogHeading`. A parameter of its own, because the Wiki folder
  keeps *See also* and is still judged by that section. The log trail is left out, or a chapter linking
  only its own logs would never read as an orphan
- [x] `vault-check -AllLinks` no longer reports a contents line (`[[#Part]]`) as a dead link

### TEST

- [x] `obsidian-mine-audit`, `vault-check` and `dossier-audit` suites green, with new cases for each change
- [x] Script review (Victor) and copy edit (Edith) on the diff, findings handled

### DEPLOY: feat/5392-chapter-links-in-prose

A page in a life hub's own-life chapter layer no longer has a *See also* section (#5392). A link to
another chapter, an event, a list or a source stands in the sentence where the connection plays; one that
fits no sentence does not belong there. `obsidian-mine-audit` reports a chapter that carries the section,
and `vault-check` can count links anywhere in a chapter's body (`-BodyLinkFolder`), its log trail left
out. Wiki pages and research reports keep *See also*. `vault-check -AllLinks` also stops reporting a
contents line as a dead link.

**Score:** 3

#### What makes this deploy extra special

Your chapters read as a biography, without a list of links at the end. **To adopt it**, pass the
own-life folder to `vault-check` as `-BodyLinkFolder` instead of `-SeeAlsoFolder`, or chapters without the
section read as orphans. The `see also heading` setting of `obsidian-mine-audit` keeps its name and now
means the opposite: chapters that still have the section are reported until their links move into the
prose. A hub's own bridge rule for this can go.

**Score:** 4

#### Pull Request

A chapter has no See also section: its links live in the prose
