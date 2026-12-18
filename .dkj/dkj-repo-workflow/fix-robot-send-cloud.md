## fix/robot-send-cloud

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

Let /robot-send file and read issues from a cloud session: accept the cloud GitHub account, use the REST API instead of GraphQL, attach the queue repo when it is not reachable.

### CREATE

- [x] Every `gh issue` call in the skill replaced by its REST equivalent (`gh api repos/...`), since a cloud session refuses GraphQL
- [x] Step 1 accepts the senders the robot's README lists (`DaveKJohn`, `davekokbwj`), the second being the account `gh` acts as in a cloud session
- [x] The skill attaches `DKJ-Solutions/dkj-robot` itself when a cloud session cannot reach it yet
- [x] The sender line has a cloud fallback where `claude auth status` cannot run
- [x] The queue repo named by its new name, `DKJ-Solutions/dkj-robot-bwj`: a cloud session refuses the redirect from the old name
- [x] "Repo-local" wording replaced: the skill runs as a personal skill on a desktop and as an account skill in the cloud

### TEST

- [x] Measured in a cloud session: `gh api user` prints `davekokbwj`, `gh issue list` answers HTTP 403 (GraphQL closed), the REST list and view commands of the skill return the queue's issues
- [~] Filing a real issue from the cloud: dropped here, the robot's README must accept `davekokbwj` first (its own PR in dkj-robot), else the robot skips it

### DEPLOY: fix/robot-send-cloud

`/robot-send` now works in a cloud session as well as on a desktop. It files and reads the queue through
the REST API, since a cloud session closes GraphQL, accepts the GitHub account a cloud session acts as,
and attaches the queue repo itself when the session cannot reach it yet. It names the queue repo by its
new name, `dkj-robot-bwj`, since a cloud session does not follow the redirect from the old one.

**Score:** 3

#### What makes this deploy extra special

N/A: the skill is local to this repo and ships in no plugin.

**Score:** N/A

#### Pull Request

robot-send works in a cloud session

