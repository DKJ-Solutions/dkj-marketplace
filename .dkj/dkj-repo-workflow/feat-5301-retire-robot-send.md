## feat/5301-retire-robot-send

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

Delete `.claude/skills/robot-send/` and record the removal (#5301). The issue says PR #5298 was closed
unmerged; it was in fact merged at 14:21Z on December 18, 2026, so its pending entry
(`feat/5296-robot-send-safety-rules`) stays as history and this entry says it is superseded.

### CREATE

- [x] Delete `.claude/skills/robot-send/` (its only file, `SKILL.md`).
- [x] `git grep robot-send` outside the release notes finds only the pending #5296 changelog entry, which
  stays as history.

### TEST

- [x] Nothing executable references the skill; the gates run in `ship-pr`.

### DEPLOY: feat/5301-retire-robot-send

**`robot-send` is retired** ([#5301](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5301)).
Colleagues have no GitHub login, so a skill that files GitHub issues for the robot served only the owner.
Work now reaches the robot as a card on the Asana board, a route tracked in
[#5302](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5302). This removal supersedes the
`feat/5296-robot-send-safety-rules` entry in this release.

**Score:** 2

#### What makes this deploy extra special

The skill lived in this repo's `.claude/skills/` and was installed by hand from `main`, not shipped in a
plugin, so a plugin user sees no change. Copies installed by hand as a personal skill
(`~/.claude/skills/robot-send/`) or in claude.ai are removed by hand.

**Score:** N/A

#### Pull Request

Retire robot-send: work reaches the robot through the Asana board
