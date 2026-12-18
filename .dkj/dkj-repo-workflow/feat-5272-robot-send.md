## feat/5272-robot-send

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

Issue #5272: the first test round of the robot experiment needs a way to send an instruction from this
machine to Claude on another one, signed in to another account. The route is a private queue repo.

### CREATE

- [x] `.claude/skills/robot-send/SKILL.md`: files the instruction in `DKJ-Solutions/robot-queue` and reads the answer back
- [x] The robot's task text and setup steps, in that repo's README

### TEST

- [x] The task's queue query runs against the new repo and returns an empty list
- [~] A full round through the robot machine: its scheduled task is set up by the owner, after this lands

### DEPLOY: feat/5272-robot-send

A repo-local `robot-send` skill sends an instruction to Claude on the robot machine through the private
queue repo `DKJ-Solutions/robot-queue`, and reads the answer back (#5272). It is a first test round: the
robot reads and reports only, and takes only the owner's own issues.

**Score:** 2

#### What makes this deploy extra special

N/A: the skill is local to this repo and ships in no plugin.

**Score:** N/A

#### Pull Request

robot-send skill: send an instruction to the robot machine
