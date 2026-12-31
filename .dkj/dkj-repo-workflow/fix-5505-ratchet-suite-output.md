## fix/5505-ratchet-suite-output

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

Issue #5505: this suite failed once in CI, and the log holds no line of the gate's own output, so the cause is
unknown. The first half of this branch makes the suite print that output.

It paid off on this branch's own CI run (52983095183, shard 5): the failure came back, and the output names it.
`git show` ran but returned no measurable exit code (#1931), and the gate reads that as an unreadable trunk. So the
branch now cures it too: a command that only reads is asked again before the gate fails.

### CREATE

- [x] Add `Assert-Exit`, which prints the run's output when the exit code is wrong, and use it for all 45 exit-code asserts
- [x] Add `Invoke-NativeReadCapture` (up to three attempts, only while the exit code is unmeasured) and use it in `Get-GitFileTextAtRef` and for the ratchet gate's `git grep` and count command

### TEST

- [x] A lost exit code is asked again and answers; three in a row still throws; a measured non-zero is not asked again
- [x] Suite green; with one expected code flipped on purpose, the failure prints the gate's own lines

### DEPLOY: fix/5505-ratchet-suite-output

`check-quality-ratchet.ps1` no longer fails now and then on a busy runner because Windows lost the exit code of a
command that worked. A read whose exit code is lost is asked again, up to three times; if it stays lost, the gate
still fails. `Get-GitFileTextAtRef` does the same for its other callers, `ship-pr` among them. The gate's suite also
prints what the gate said when an exit code is wrong.

**Score:** 2

#### What makes this deploy extra special

A repo that runs the quality ratchet no longer gets an occasional red check on a branch where nothing rose.

**Score:** 2

#### Pull Request

The quality-ratchet gate asks a read again when its exit code was lost
