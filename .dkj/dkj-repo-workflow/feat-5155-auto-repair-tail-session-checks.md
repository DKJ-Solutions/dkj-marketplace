## feat/5155-auto-repair-tail-session-checks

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

The first step of #5155: `consumer-sessioncheck`, the check the issue names first. The walk over the
other seven `[ERROR]`-emitting checks stays on #5155 (shipped with `-NoResolves`).

### CREATE

- [x] `plugin-versions.ps1 -Brief` (both copies): a `behind` row whose action is a paste-ready `claude plugin update` / `claude plugin marketplace update` ends in `-- run the update-plugins skill. (auto-repair)`. Rows without a command, and `not-installed`, keep no tail.
- [x] `check-consumers.ps1`: "machine record is on vX, source on vY" now names `update-plugins -AllCheckouts` and ends in `(auto-repair)`. The disagreeing-records failure keeps no tail (a judgement).

### TEST

- [x] `Get-SessionErrorSummaryLine` on a grouped consumer line and a brief `behind` line: both count as auto-repair ("all to be repaired by Claude in its first turn"). The grouping in `consumer-sessioncheck` keeps the message last, so the tail survives the fold.
- [x] The two `plugin-versions.ps1` copies are byte-identical. The two suites that pin the brief `behind` line verbatim (`plugin-versions.tests`, `consumer-sessioncheck.tests`) now expect the tail.

### DEPLOY: feat/5155-auto-repair-tail-session-checks

A plugin that is behind no longer reads as something the person must handle: `consumer-sessioncheck`'s
"behind" errors, on both the consumer path (`plugin-versions -Brief`) and the source-repo path
(`check-consumers`), now end in `(auto-repair)` and name the `update-plugins` skill. Per the
constitution's rule on session-check errors (#5138), the session runs that update in its first turn
unasked, and the session-start summary counts these errors as Claude's to repair (#5155, first step).

**Score:** 3

#### What makes this deploy extra special

The most common session-start error, a plugin one release behind, is now repaired by the session instead of waiting on the person to read it and act.

**Score:** 3

#### Pull Request

Session checks: auto-repair tail on mechanically repairable errors
