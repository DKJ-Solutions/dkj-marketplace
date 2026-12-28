## feat/5463-revert-sibling-collapse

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

Inbound #5463: the consumer vault's owner decided on 2026-12-28 that sibling folders may mix expanded
and collapsed. Revert #5430 (PR #5432, merged, not yet released) in the four files it changed; nothing
has touched them since, so they are restored to their state before that merge. The icon rule (#5428)
stays; its one pointer to the expanding rule is reworded.

### CREATE

- [x] Restore `specialist-04-03-manual.md`, `vault-check/SKILL.md`, `vault-check/check-links.ps1` and
  `scripts/tests/vault-check.tests.ps1` to `4bdd86fde^1` (the trunk before PR #5432)
- [x] The icon rule's vault-root exception no longer cites the sibling rule for expanding (#5430)
- [~] #5432's pending entry in `CHANGELOG.md` stays: that file is written by the fold; this entry says it
  reverts that one, so both read together in the next release notes

### TEST

- [x] `vault-check.tests.ps1`: 70 passed, 0 failed, the #5430 cases gone with the rule
- [x] No `snippet-mixed` or #5430 reference is left under `plugins/` or `scripts/`

### DEPLOY: feat/5463-revert-sibling-collapse

Reverts the sibling rule for expanding (#5430), which has not shipped in a release yet. Sibling folders
in a vault may mix expanded and collapsed folders again: an endpoint folder collapses and a folder with
subfolders expands, whatever its siblings do. `vault-check` no longer reports `endpoint-snippet-mixed`.
The icon rule stays: sibling folders all have an icon or none do.

**Score:** 2

#### What makes this deploy extra special

The entry for PR #5432 no longer applies: your vault's snippet lists each endpoint on its own, as before
that change.

**Score:** 2

#### Pull Request

Ian: revert #5430, sibling folders may mix expanded and collapsed

