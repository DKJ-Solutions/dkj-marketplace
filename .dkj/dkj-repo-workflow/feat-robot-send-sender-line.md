## feat/robot-send-sender-line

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

- [x] robot-send gains a step that reads the signed-in Claude account and ends the issue body with a `Sent by:` line

### TEST

- [x] `claude auth status` on this machine prints JSON with an `email` field, which the step reads

### DEPLOY: feat/robot-send-sender-line

`/robot-send` now ends every instruction it files with a `Sent by:` line naming the Claude account
signed in on the sending machine, read from `claude auth status`. It is a label for whoever reads the
queue, not proof: the robot still decides by who filed the issue.

**Score:** 2

#### What makes this deploy extra special

The skill is repo-local to this checkout and reaches no subscriber.

**Score:** N/A

#### Pull Request

robot-send names the sending Claude account in the issue

