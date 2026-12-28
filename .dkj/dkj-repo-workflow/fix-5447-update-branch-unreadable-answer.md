## fix/5447-update-branch-unreadable-answer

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

Issue #5447: `ship-pr`'s forward lap refused a healthy PR (#5429) because GitHub's answer to
`update-branch` arrived as truncated JSON (`unexpected end of JSON input`), which
`Get-UpdateBranchOutcome` classified as `failed`. Direction taken from the issue: on an unreadable
answer, re-read the PR head (moved = accepted), otherwise repeat the call a bounded number of times;
a conflict or permission answer keeps refusing at once.

### CREATE

- [x] `forward-lane-lib.ps1`: a fifth outcome, `unreadable`, for gh's JSON-decoder sentences, and a pure `Get-UnreadableForwardDecision` (head moved -> forwarded, budget left -> retry, else failed)
- [x] `ship-pr.ps1`: `Get-PrHeadOidNow`, and step 3b's forward repeats an unreadable call up to three times, resolving it against the head before refusing
- [x] Plugin mirrors of both scripts kept byte-identical

### TEST

- [x] `forward-lane-lib.tests.ps1`: the measured sentence and a malformed body read `unreadable`, a conflict still wins, the decision's six cases, and the structural assert that ship-pr uses it -- 128 pass, 0 fail standalone (the gate runs the full suites at ship)

### DEPLOY: fix/5447-update-branch-unreadable-answer

`ship-pr` no longer refuses a healthy pull request when GitHub's answer to `update-branch` arrives
cut off (`unexpected end of JSON input`). It reads the PR's head again: a head that moved means the
forward was accepted, and an unmoved one is asked again, up to three times, before the refusal it
made before (#5447). A conflict or a permission error still refuses at once.

**Score:** 2

#### What makes this deploy extra special

A truncated answer from GitHub no longer labels a green PR `merge-on-green-refused`, so the
merge-on-green sweep stops skipping it until somebody intervenes by hand.

**Score:** 2

#### Pull Request

ship-pr: an unreadable update-branch answer is re-read, not refused
