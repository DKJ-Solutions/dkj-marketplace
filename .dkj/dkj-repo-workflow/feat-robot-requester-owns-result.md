## feat/robot-requester-owns-result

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

The owner's decision (Maikel, December 28, 2026), made to end the confusion of colleagues waiting to be
asked: a colleague who hands the Asana robot a card carries the responsibility for the result. No
requester is a developer or has a GitHub account, so the robot shows nobody a preview to approve and
asks nobody whether a pull request may merge. It takes full control, up to the merge into the trunk, and
the requester looks at the result as soon as possible once it has merged. This replaces #5374's per-repo
standing permission: a visible result no longer parks for the owner. It overlaps the parked
`fix/5451-robot-extension-no-preview-route`, which keeps step 5d's letter, so "skip d" there stays true.

### CREATE

- [x] `bwj-asana-sweep.md`: the requester paragraph, step 5c's preview as a place to look, step 5d never parks (and unparks an earlier round's branch), step 6's statuses lose `parked for review` and carry the link with `shipped` only
- [x] `dkj-asana-robot.md`: the requester paragraph, and a visible result merges under the carve-out
- [x] Constitution (`plugins/dkj-repo-workflow/CLAUDE.md`): the robot carve-out from both halves of the visible-result rule
- [x] `robot-machine` SKILL.md: the approval bullet, and a new section "The requester owns the result"
- [x] `scheduled-tasks` SKILL.md and the BWJ README: the same rule, pointing at `robot-machine`
- [x] `asana-comment-text.ps1` help example and its test: `shipped` instead of the retired status

### TEST

- [x] Reviews (Victor, Edith, Sebastian) on the diff: the constitution carve-out now names the production bound and 5d defers to 5f; `dkj-asana-robot` treats a CI runner change as live and both rounds have `waiting on development` for a pull request they leave open; the `robot-machine` section moved below the paragraph its list owns. Declined: unparking only a robot-set `awaiting-review-dev`, because the robot's `gh` account is the owner's, so the label's actor cannot tell the two apart; the owner holds work back by not handing the card to the robot

### DEPLOY: feat/robot-requester-owns-result

The Asana robot now merges a visible result into the trunk by itself, in every store repo, instead of
parking it for the owner unless the repo's facts rule granted a standing permission (#5374). Its
requester is taken to be no developer without a GitHub account, so it never shows them a preview to
approve and never asks whether something may merge: once the card says `shipped`, the requester looks at
the result as soon as possible and comments on the card when it does not work. The status `parked for
review` is gone; a pull request the round leaves open (a trunk that deploys to production, a required
review) reads `waiting on development: <reason>`. The constitution names the robot as the carve-out from
the visible-result rule, and `robot-machine` carries the rule in full. A store's facts rule that grants
the robot the standing permission is no longer read, and can be removed.

**Score:** 3

#### What makes this deploy extra special

A store running the robot gets its colleagues' visible changes merged without the owner's look, so a
round no longer stalls while the owner is away. The owner's check before the merge is gone; the
requester's look after the merge and the release step before live are what remain.

**Score:** 4

#### Pull Request

The robot takes full control and the requester owns the result

