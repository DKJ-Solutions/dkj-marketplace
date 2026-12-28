## fix/5471-handover-link-verified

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

Resolves #5471: `build-handover-page.ps1` printed a link from a stale Admin state file without asking the port whose
Admin it is. The check already existed as `Get-GeneralPagesUrl` (the `/whoami` root hash), so the builder uses it.

### CREATE

- [x] The builder loads `general-pages-state.ps1` and prints the link only where `Get-GeneralPagesUrl` confirms the port is this checkout's Admin; otherwise it prints the exact line that starts Admin (the dev-preview hook with `-RepoRootOverride`) and says a second run prints the link. The "next session start starts it" sentence, which predates Admin being off by default, is gone.
- [x] Admin answers `/dev/handover/<name>` for a name this machine holds no handover of with a 404, still with the page that says so.
- [x] `PREVIEW-portable.md` names the check and the start line.

### TEST

- [x] `handover-page.tests.ps1`: three new asserts. Without Admin, the builder prints no link and does print the start line for the fixture's root. With a stale state file naming a general pages port, it still prints no link. And an absent handover reads as no model and no error, the pair the server turns into a 404. 47 passed, 0 failed.

### DEPLOY: fix/5471-handover-link-verified

`build-handover-page.ps1` now prints the handover link only where the port in the Admin state file answers `/whoami`
with this checkout's root hash. Otherwise it prints the line that starts this checkout's Admin, and Admin answers an
unknown handover name with a 404 instead of a 200 (#5471).

**Score:** 2

#### What makes this deploy extra special

A store owner who receives a preview handover no longer gets a link that opens another store's empty Admin page.
Since Admin went off by default, the session now gets the line that starts Admin, and the second run's link works.

**Score:** 3

#### Pull Request

build-handover-page: a handover link only where this checkout's Admin serves it

