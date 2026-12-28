## feat/5430-sibling-folders-collapse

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

Inbound #5430, the companion to #5428: sibling folders all expand or all stay collapsed, above the
endpoint rule (#4953), the vault root excepted (the consumer's bridge rule names the vault root). The
rule in text alone would contradict `vault-check`, which reports an unlisted endpoint as
`endpoint-snippet-missing` and a listed non-endpoint as `endpoint-snippet-stale`, exactly the two states a
mixed sibling group may now be in. So the check changes in the same branch.

### CREATE

- [x] Ian's manual: the sibling rule beside the endpoint rule, above it, with the vault-root exception and
  the folder note of a collapsed non-endpoint showing its subfolders.
- [x] `check-links.ps1`: a mixed sibling group (an endpoint beside a non-endpoint, parent not the vault
  root) is judged as a whole: its members are never missing or stale, and `endpoint-snippet-mixed:
  <parent>` names a group that is half listed; the summary line counts them.
- [x] `vault-check/SKILL.md`: the new finding.

### TEST

- [x] `scripts/tests/vault-check.tests.ps1`: 79 passed, 0 failed. New: mixed group all listed, none listed,
  half listed (one `mixed` line), and the vault root's children keeping the old rule. The existing
  fixture's `Mine` (listed `Log` beside unlisted `Plans`) is now a half-listed mixed group, asserted as such;
  its missing and stale assertions are unchanged.

### DEPLOY: feat/5430-sibling-folders-collapse

Sibling folders in a vault either all expand in the file explorer or all stay collapsed, and
`vault-check` judges such a group as a whole.

**Score:** 2

#### What makes this deploy extra special

Where an endpoint folder sits beside folders that are not endpoints, your vault no longer has to collapse
it on its own. The siblings all expand or all stay collapsed, and `vault-check` stops calling that
missing or stale. It reports `endpoint-snippet-mixed` for a group your snippet lists only halfway. The
folders at your vault's top level may still mix.

**Score:** 2

#### Pull Request

lifehub: sibling folders all expand or all stay collapsed

