## fix/5335-dead-writer-pid-held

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

Issue #5335 inferred a timing window between the fixture's writer exiting and the probe. The fixture
already calls `WaitForExit()`, so that reading does not hold. What does: `Get-DeadProcessId` returned
only the number, so the `Process` object (and the last handle to the exited process) could be
collected before the asserts, letting Windows hand the pid to a process in a parallel gate lane; the
fixture sets `writerStartTicks = 0`, which disables the reuse guard, so that process reads as a live
writer. The failed shard ran on `windows-2025-vs2026` with four lanes.

### CREATE

- [x] `scripts/tests/run-progress.tests.ps1`: `Get-DeadProcessId` keeps the exited `Process` object in `$script:deadHandles`, and teardown disposes it, so the pid stays reserved while both dead-pid fixtures (sections 3 and 7b) read it

### TEST

- [x] Probe: an exited process whose handle is still held is not returned by `Get-Process -Id` (False), so holding the handle does not turn the dead writer alive
- [x] `run-progress.tests.ps1` standalone: 86 of 86 pass

### DEPLOY: fix/5335-dead-writer-pid-held

Inside this repo only: a flaky assert in a required CI shard that blocked `merge-when-green` once
(#5335). The fix is test-only and does not reach a consumer.

**Score:** 1

#### What makes this deploy extra special

N/A -- a test fixture; nothing a user of the plugins sees changes.

**Score:** N/A

#### Pull Request

run-progress tests: hold the dead writer's handle so its pid cannot be reused mid-assert

