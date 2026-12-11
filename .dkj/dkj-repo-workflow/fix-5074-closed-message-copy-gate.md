## fix/5074-closed-message-copy-gate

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

Issue #5074: PR #5071 changed the `asana-closed-message.yml` template and merged green with this repo's
own copy behind it, because `closed-message-sessioncheck.tests.ps1` only ever runs the check against
fixtures. Verified before the repair: every case in that suite passes a scratch root, and no other gate
compares the live copy with the template. The repair the issue proposes, an assert in that suite, is the
smallest one: CI runs the whole pool on any PR that is not asset-only, and the suite now names the copy's
path, so the local selection maps a change to it as well.

### CREATE

- [x] `scripts/tests/closed-message-sessioncheck.tests.ps1`: two asserts run the session check against
  this repo's own tree with the `DKJ-Solutions/dkj-marketplace` slug -- the copy exists, and it does not
  differ from the tree's template (line endings and the `ref:` pin aside, by the check's own comparison).

### TEST

- [x] The suite on its own: 110 passed, 0 failed.
- [x] With a line appended to `.github/workflows/asana-closed-message.yml`: the new assert fails
  (109 passed, 1 failed), so a template edit that leaves the copy behind is now red at the PR. The probe
  line was reverted.

### DEPLOY: fix/5074-closed-message-copy-gate

The `closed-message-sessioncheck` suite now holds this repo's own `asana-closed-message` workflow copy to
the tree's template, using the session check's own comparison. Before this, the suite read fixtures only,
so #5071 merged a template edit with the copy behind it and only the next session start reported it as
an `[ERROR]`. A PR that changes one of the two files without the other now fails the test gate (#5074).

**Score:** 2

#### What makes this deploy extra special

Nothing reaches a consumer: the assert runs in this repo's own test gate and ships in no plugin.

**Score:** N/A

#### Pull Request

Hold this repo's asana-closed-message workflow copy to its template in the suite
