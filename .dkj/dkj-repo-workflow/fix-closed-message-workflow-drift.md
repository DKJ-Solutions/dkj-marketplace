## fix/closed-message-workflow-drift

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

- [x] Copy the template's `types:` comment (#5066) into `.github/workflows/asana-closed-message.yml`, keeping the v8.13.0 scripts pin

### TEST

- [x] `closed-message-sessioncheck.ps1` from the tree prints nothing: the copy matches its template, pin aside

### DEPLOY: fix/closed-message-workflow-drift

This repo's own `asana-closed-message` workflow matches its template again, so the session start no longer reports it as differing. PR #5071 had added a comment to the template's `types:` block without carrying it into the copy. The missing gate behind that is #5074.

**Score:** 1

#### What makes this deploy extra special

N/A: a comment in this repo's own workflow copy; nothing a consumer takes changes.

**Score:** N/A

#### Pull Request

Bring the asana-closed-message workflow copy back in line with its template

