## feat/5420-vault-reorg-sync-rule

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

Inbound #5420: a consumer measured Obsidian Sync restoring the old paths after a folder reorganisation
(15 stale copies), and a session-start check reading a vault Sync was still pulling (about 1,900 files,
about 7,200 nine minutes later). The working rule goes where it is read: the move steps in `vault-move`,
and the read-after-start rule in Ian's hard rules, pointing to the skill.

### CREATE

- [x] `vault-move/SKILL.md`: a section *Under Obsidian Sync, a move waits for every device*, with the two
  steps before a rename or folder move and the measured stale copies.
- [x] Ian's manual (`specialist-04-03-manual.md`), hard rules: a vault under Obsidian Sync is read only
  once Sync has finished (the creation-time trap and the measured file counts), linking to `vault-move`
  for the move steps.

### TEST

- [x] Doc-only change; no script or suite touched. The relative link `../skills/vault-move/SKILL.md`
  matches the existing links in the same manual. The gates run in `ship-pr`.

### DEPLOY: feat/5420-vault-reorg-sync-rule

Ian's manual and the `vault-move` skill now say how to reorganise a vault kept in step by Obsidian Sync
without Sync bringing the old paths back.

**Score:** 2

#### What makes this deploy extra special

If you sync your vault with Obsidian Sync, a folder move now waits until Sync has finished on every
device, and runs while Obsidian is open. Otherwise a device that still has the old layout writes it
back as stale copies. After a device has been away, the session also waits for Sync to finish before
it reads the vault. A note that has just arrived keeps its old creation time, so a "created today"
check finds nothing.

**Score:** 2

#### Pull Request

lifehub: a vault reorganisation waits for Obsidian Sync on every device

