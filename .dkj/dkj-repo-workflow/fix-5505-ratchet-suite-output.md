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
unknown. This branch does not cure that failure. It makes the next one say which path exited.

### CREATE

- [x] Add `Assert-Exit`, which prints the run's output when the exit code is wrong, and use it for all 45 exit-code asserts

### TEST

- [x] Suite green; with one expected code flipped on purpose, the failure prints the gate's own lines

### DEPLOY: fix/5505-ratchet-suite-output

A failed exit-code assert in `quality-ratchet.tests.ps1` prints what the gate said, so a one-off CI failure can be
diagnosed from its log. The failure of #5505 itself is not explained by this.

**Score:** 2

#### What makes this deploy extra special

N/A

**Score:** N/A

#### Pull Request

The quality-ratchet suite prints the gate's output when an exit code is wrong
