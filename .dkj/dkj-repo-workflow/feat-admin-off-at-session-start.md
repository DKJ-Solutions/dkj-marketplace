## feat/admin-off-at-session-start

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

The owner uses neither Admin nor the product port, and wants both stopped for now rather than started at every
session start. The code stays, behind one switch that is off by default.

### CREATE

- [x] `hooks.json`: the dev-preview entry ends in the shell unless `DKJ_DEV_PREVIEW` is `1`
- [x] the hook's header, Admin's README and `Get-DevPreview`'s comment say so
- [x] a test pins the registration

### TEST

- [x] the registered command run in Git Bash with the variable unset, `0` and `1`
- [x] `dev-preview-sessionstart.tests.ps1`

### DEPLOY: feat/admin-off-at-session-start

Admin and a repo's product server no longer start at session start. The dev-preview hook ends in the shell,
before PowerShell starts, unless `DKJ_DEV_PREVIEW` is `1`. This replaces the "every session" half of #3643: the
servers, their pages and `Get-DevPreview` are unchanged.

**Score:** 3

#### What makes this deploy extra special

A session starts without the Admin and product servers, and without the line that linked them. **To keep
them**, set `"env": { "DKJ_DEV_PREVIEW": "1" }` in `~/.claude/settings.json` or in one repo's
`.claude/settings.json`. To start them once, run the plugin's `hooks/dev-preview-sessionstart.ps1` from the
repo's root.

**Score:** 4

#### Pull Request

Admin and the product no longer start at session start

