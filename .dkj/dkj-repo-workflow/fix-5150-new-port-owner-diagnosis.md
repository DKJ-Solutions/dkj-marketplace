## fix/5150-new-port-owner-diagnosis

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

#5150 recurred for the third time (merge-batch run 52287083725) and turned a batch of five pull requests red.
The assert `and a new process holds the product port` combines three conditions and printed none of them, so
no log could say which one failed. The hook itself already waits for the port and treats a failed
`Get-NetTCPConnection` read as "nobody listens"; the test's own after-read had no such tolerance.

### CREATE

- [x] `scripts/tests/dev-preview-sessionstart.tests.ps1`: the after-read of the product port's owners is retried for
      up to 10 s while it is not yet exactly one owner other than the one before, and the assert message now names
      the owners before and after. A restart that kept the old pid still fails, now with both pids in the log.

### TEST

- [x] The suite runs under ship-pr's gate and CI; the change touches only the one assert and the read before it.

### DEPLOY: fix/5150-new-port-owner-diagnosis

The dev-preview suite's restart assert (`and a new process holds the product port`) failed three times on CI
without saying which of its three conditions failed, and its last failure turned a merge batch of five pull
requests red ([#5150](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5150)). The test now re-reads the
port's owners for up to 10 s while the CIM read has not yet settled on one new owner, and the assert names the
owners before and after, so a real recurrence is diagnosable from the log.

**Score:** 2

#### What makes this deploy extra special

N/A: a test-only change; nothing a user of the plugins runs changes.

**Score:** N/A

#### Pull Request

dev-preview test: the restart's new-owner assert settles and names what it saw

