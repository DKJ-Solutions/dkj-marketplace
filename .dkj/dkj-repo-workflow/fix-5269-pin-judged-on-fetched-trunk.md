## fix/5269-pin-judged-on-fetched-trunk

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

Issue #5269: step 2b ran `move-scripts-pin -DryRun` on an un-fetched trunk (measured 4 behind origin),
so it reported a pin move origin had already merged, then failed on the branch that move left. Repair:
fast-forward the trunk with the existing `Invoke-TrunkFastForward` before the probe. The second-store
side effect in that issue (advice to ship-pr from a merged pin branch) is a separate subject, filed as #5270.

### CREATE

- [x] `scripts/task/update-plugins.ps1` (and its byte-identical mirror): before the probe, a trunk
      checkout whose origin is one of the two organisations is fast-forwarded; synced/current judge,
      a failed fetch returns 'warned', a dirty or diverged trunk returns 'skipped', off-trunk unchanged.
- [x] Docstring of `Invoke-ScriptsPinStep` carries the FETCH FIRST (#5269) paragraph.

### TEST

- [x] `update-plugins.tests.ps1` scenario 48: origin already carries the pin move, the local trunk is
      behind -- fast-forwarded, no `[WOULD]`, no branch cut, no `FAILED`, exit 0.
- [x] Scenario 49: origin unreachable -- the pin is not judged, no pin script run, no branch, summary
      reads "not judged". Suite standalone: 278 pass, 0 fail.

### DEPLOY: fix/5269-pin-judged-on-fetched-trunk

`update-plugins` step 2b now fast-forwards a store's trunk to origin before it judges the Asana
workflows' scripts pin. Before, a trunk behind origin reported a pin move that origin had already
merged, then failed with "the branch already exists, but it has no PR at all" and exited 1. If origin
cannot be fetched, or the trunk is dirty or has diverged, the step now says so and writes nothing.

**Score:** 2

#### What makes this deploy extra special

An `-AllCheckouts` run no longer fails on a store whose pin already moved on origin.

**Score:** 2

#### Pull Request

update-plugins step 2b judges the scripts pin on a fetched, fast-forwarded trunk

