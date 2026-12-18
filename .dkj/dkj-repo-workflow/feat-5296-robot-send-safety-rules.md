## feat/5296-robot-send-safety-rules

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

### CREATE

- [x] `.claude/skills/robot-send/SKILL.md`: the "test round, read-only" paragraph now states the robot's
  new rule (the constitution's safety rules plus the skills' own procedural writes), and Send step 2 stops
  only on the six things the robot may never do, mirrored from the queue README's task text, step 4.

### TEST

- [x] Read against the queue README on `main` (DKJ-Solutions/dkj-robot-bwj#18, merged): the six limits
  in step 2 match its step 4 line for line. The repo publishes no releases, so `main` is the live rule.

### DEPLOY: feat/5296-robot-send-safety-rules

`robot-send` no longer refuses an instruction that asks the robot to change something. It mirrors the
queue's new rule: the robot follows the `dkj-repo-workflow` constitution's safety rules and may make the
skills' own procedural writes, and the skill stops only on what the robot may never do (a live push, a
release, a message to a person, marking an Asana task complete, merging a visible change unseen, showing
credentials, changing the machine). That is what lets test round 5 send `asana-dave-todo-sweep` and
`asana-dave-inprogress-sweep` to the robot.

**Score:** 3

#### What makes this deploy extra special

The skill lives in this repo's `.claude/skills/` and is installed by hand from `main`, not shipped in a
plugin, so a plugin user does not see it change.

**Score:** N/A

#### Pull Request

robot-send: mirror the robot's new safety-rules limit instead of read-only

