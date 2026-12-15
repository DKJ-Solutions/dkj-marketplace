## feat/5138-sessioncheck-auto-repair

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

Mark each session-check [ERROR] the session may repair unprompted, count those apart in the person-visible summary line, and add the rule that the first turn repairs them without being asked.

### CREATE

- [x] `sessioncheck-summary.ps1` (all four byte-identical copies): an `[ERROR]` line ending in `(auto-repair)` is counted apart, and the person-visible line reads "N errors, M of them to be repaired by Claude in its first turn", naming the errors that need the person first.
- [x] `closed-message-sessioncheck.ps1`: the tail on the findings measured as the most frequent. These are an Asana-linked issue open after its -NoResolves merge (5), reach-labelled issues with no card, open and closed (6), with no Why section (6b), and the kind labels (7). FINDING 8 gets no tail, because its repair is a message to a person.
- [x] The constitution: the rule that the first turn makes those repairs unasked, inside the safety rules. The finding is verified first, and a case that needs a choice stays reported.
- [x] Review (security): a foreign value could have supplied the tail. `Format-SafePathToken`, `Format-SafeProseToken` (all four copies of `check-report-lib.ps1`) and the dispatcher's `Format-DispatchSafeText` now rewrite it to `(auto repair)`.

### TEST

- [x] `sessioncheck-dispatch.tests.ps1`: three asserts on the split count, a CRLF line, and a tail that does not end the line.
- [x] `closed-message-sessioncheck.tests.ps1`: findings 5 and 7 end in the tail.
- [x] `check-report-lib.tests.ps1` and the dispatcher's throwing-check case: a bracketed, recased or path-ending tail from a foreign value is rewritten.

### DEPLOY: feat/5138-sessioncheck-auto-repair

A session-check `[ERROR]` can now end in `(auto-repair)`: a mechanical repair the session makes in its first turn without being asked, beside the first assignment. The summary line at session start says how many of the errors Claude will repair, and names the ones that need you first ([#5138](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5138)). `dkj-repo-workflow-bwj`'s closed-message check marks its card, label and go-live findings that way. A repair the safety rules keep for the owner never carries the tail.

Every person who opens a session sees it, at almost every start.
**Score:** 2

#### What makes this deploy extra special

You no longer have to ask "fix the session-check errors" before starting work. What is left for you are the errors that need your judgement.
**Score:** 2

#### Pull Request

Session start repairs the session-check errors it can

Plugins: dkj-repo-workflow, dkj-repo-workflow-bwj, dkj-specialists-developers, dkj-specialists-shopify

