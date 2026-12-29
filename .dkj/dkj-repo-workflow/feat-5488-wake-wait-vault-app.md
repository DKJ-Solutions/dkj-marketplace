## feat/5488-wake-wait-vault-app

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

Issue #5488: the wait in `fresh-wake.md` reads boot and wake only, while Obsidian Sync runs only when Obsidian does.

### CREATE

- [x] `fresh-wake.md`: the start of the vault's app as a third moment, starting the app where it is not running, and
      going on with one line where it cannot be started; only for a vault its own app syncs.
- [x] The one-line pointer in the five skills that follow the page.

### TEST

- [x] Ran the issue's command on a machine with two Windows accounts signed in: the other account's Obsidian is listed and
      its `StartTime` answers "access denied". The page's command therefore filters on the run's own session; run
      again, it returns nothing for that app and a time for a process of the own session.
- [~] Starting Obsidian from the page's `Start-Process` line: not run, it would open an app on the owner's screen. The
      `obsidian://` handler is registered on this machine.

### DEPLOY: feat/5488-wake-wait-vault-app

All five scheduled life hub routines follow one wait page, which now also counts the 15 minutes from the start of the
vault's own app, where that app is what syncs the vault (#5488).

**Score:** 2

#### What makes this deploy extra special

A scheduled life hub run on a vault that Obsidian Sync keeps up to date no longer starts on a stale vault because Obsidian was
still closed: it starts Obsidian when needed and waits until it has run 15 minutes. A hub whose vault is synced by a
separate service keeps the wait it had. The consuming repo's own facts say which of the two a hub has.

**Score:** 3

#### Pull Request

The lifehub wake wait also counts from the start of the vault's app
