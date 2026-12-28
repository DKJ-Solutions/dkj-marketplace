## fix/5419-trunk-count-diagnosis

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

#5419 (three instances on `suites (6)`): update-plugins' pin block intermittently reported "origin could
not be fetched (could not count the commits between the trunk and origin)". The fetch itself passed: the
failure is `Get-TrunkSyncCount`, which discarded stderr and folded every failure (non-zero exit, timeout,
unmeasured exit, a short read with exit 0) into one bare -1. The issue asks for the native exit and stderr
in the output, so the cause can be fixed rather than retried around; this branch is that, not a guess at
the cause.

### CREATE

- [x] `trunk-sync-lib.ps1` (plugin copy and its byte-identical mirror): `Get-TrunkSyncCount` keeps
  stderr and, on -1, leaves the range, the exit code (or a timeout, or an unmeasured exit), a short read
  and git's first line in `$script:TrunkSyncCountWhy`; `Invoke-TrunkFastForward` appends both counts'
  reasons to the `could not count` detail, which update-plugins already prints.

### TEST

- [x] `scripts/tests/trunk-sync.tests.ps1`: 66 passed, 0 failed. New: a good count leaves no reason; a
  range git cannot count is -1 with `exit 128` and git's `fatal:` line in the reason.
- [x] `scripts/tests/native-capture.tests.ps1`: the bounded-site audit moves 155 -> 156 for the new
  `rev-list --count` capture, audited on the line above the assert.

### DEPLOY: fix/5419-trunk-count-diagnosis

When the trunk sync cannot count the commits between the trunk and origin, its message now says why:
git's exit code, a timeout or a short read, and git's own first line.

**Score:** 1

#### What makes this deploy extra special

Prevents nothing yet on its own: it makes an intermittent "could not count the commits" failure (seen
three times on CI) diagnosable on its next occurrence, instead of a re-run.

**Score:** 1

#### Pull Request

trunk-sync: a failed commit count says why

