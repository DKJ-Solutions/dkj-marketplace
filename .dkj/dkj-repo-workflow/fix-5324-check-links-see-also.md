## fix/5324-check-links-see-also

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

#5324: since #5322 a chapter-layer page links other chapters under *See also*, not in link properties,
so `check-links.ps1` would call every one an orphan. Give it a folder whose strong links come from that
section.

### CREATE

- [x] `check-links.ps1`: `-SeeAlsoFolder` and `-SeeAlsoHeading` (default `See also`); for a note in that folder the strong links are the wikilinks under the heading (any level, until the next heading of the same or higher level, fenced code skipped), counted for orphans and dead links; the weak property is still read
- [x] `vault-check/SKILL.md`: usage line and the orphan and dead-link descriptions

### TEST

- [x] `scripts/tests/vault-check.tests.ps1`: a new block covers the baseline without the flag, the section counting in and out, an empty section, a deeper subheading, the next heading ending it, a fenced `#` line, a dead target, a note outside the folder, the `Zie ook` heading and both refusals -- 63 passed, 0 failed

### DEPLOY: fix/5324-check-links-see-also

A life hub's vault check can now read a chapter page's links from its *See also* section: pass
`-SeeAlsoFolder` with the chapter folder (and `-SeeAlsoHeading 'Zie ook'` in a Dutch hub), and a page
linked there is no longer reported as an orphan, while a dead link under that heading is named. Without
the flag nothing changes.

**Score:** 3

#### What makes this deploy extra special

The orphan check stops flagging every chapter page once chapters lose their link properties.

**Score:** 1

#### Pull Request

vault-check: check-links reads the See-also section of a chapter-layer page

