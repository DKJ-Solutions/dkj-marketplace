## docs/5303-robot-setup-notes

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

The private queue repo's README (`DKJ-Solutions/dkj-robot-bwj`) holds robot setup knowledge measured on
the robot machine, and nowhere in this repo. Move the generic steps into `robot-machine` beside the
requirements they serve, and the BWJ account fact into `dkj-repo-workflow-bwj`, so the queue repo can be
archived. The queue-only parts (sender list, `ROBOT STARTED`/`ROBOT RESULT` protocol, task text, "If
something sticks") go with the repo; the task text's limits are for #5302's prompt to restate.

### CREATE

- [x] `robot-machine`: new "Setting it up" section -- `gh` install and sign-in (requirement 3), the
      local Code-tab task and why not a cloud or Cowork task, keep the app open, Run now, first-run
      permissions. The README's subscription-login assumption is not carried over: the section says the
      API key of requirement 1 pays, never the app's sign-in.
- [x] `robot-machine` "Not here yet": no longer claims the scheduled task is missing; the prompt is.
- [x] `dkj-repo-workflow-bwj` README: new "The BWJ robot" section -- the robot works under `maikel-bwj`,
      with the pointer to #5302's route.

### TEST

- [x] Every README setup step is placed or deliberately left with the queue repo (PLAN).
- [x] The new anchor `#setting-it-up` matches the heading; the bwj README's relative link resolves to
      `plugins/dkj-repo-workflow/skills/robot-machine/SKILL.md`.
- [x] Remaining `dkj-robot-bwj` references are all in `robot-send`, which #5301 retires.

### DEPLOY: docs/5303-robot-setup-notes

**`robot-machine` now says how to set the robot up, not only what it must meet**
([#5303](https://github.com/DKJ-Solutions/dkj-marketplace/issues/5303)). A new "Setting it up" section
carries the steps measured on the robot machine: installing and signing in `gh`, why the scheduled task
must be a local task from the Code tab of the desktop app (a cloud task refuses GraphQL `gh` calls, and
the Cowork side has no Windows `gh`), and allowing only the commands the first run needs. It also states
that the API key pays for the runs, never the app's own sign-in. The `dkj-repo-workflow-bwj` README now
names the account the BWJ robot works under.

**Score:** 2

#### What makes this deploy extra special

N/A: setup notes moved from a private repo into the plugin, with no behaviour change.

**Score:** N/A

#### Pull Request

robot-machine: take over the robot setup notes from the queue repo's README

