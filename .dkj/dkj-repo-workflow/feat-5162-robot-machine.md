## feat/5162-robot-machine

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

Phase 2 of the robot experiment (one central PC running Claude Code that works a queue of GitHub issues
colleagues file). Phase 1 decided the route (a GitHub issue queue, worked by `github-issues-sweep`) and the
authentication (a Console API key, never one person's subscription, per Anthropic's Claude Code legal
page). This branch delivers phase 2's first task: the requirements a robot machine must meet, as a check
any PC can run. The queue label, the intake format, approval rules and the scheduled task are later phases.

### CREATE

- [x] `scripts/task/check-robot-machine.ps1`: six read-only checks (API key, claude, gh, git identity, marketplace clone, sleep on AC), never prints the key; `-FactsFile` test seam
- [x] registered as a shared script (`shared-scripts-lib.ps1`), mirrored into `dkj-repo-workflow`, row in the plugin's `scripts/README.md`
- [x] `robot-machine` skill page: the requirements table, why an API key and never a subscription, how to run the check

### TEST

- [x] `scripts/tests/check-robot-machine.tests.ps1`: 24 asserts, every verdict through the facts seam plus one real run that sets a fake key and asserts it is never printed
- [x] real run on this machine: `[ERROR]` api-key (no key set), `[INFO]` sleeps after 120 minutes, the other four `[OK]`
- [x] `shared-scripts.tests.ps1` green (1469 asserts), `check-plugin-integrity.ps1` green after the README row

### DEPLOY: feat/5162-robot-machine

This repo's developers gain a tested, mirrored check script and a skill page; nothing existing changes.

**Score:** 2

#### What makes this deploy extra special

**There is now a check for the robot machine.** Which PC becomes the central Claude Code robot is still open, so the requirements are written as a list any machine can be checked against in one run. The new `robot-machine` skill names six of them: a Console API key (`ANTHROPIC_API_KEY`), Claude Code, a signed-in `gh`, a git identity, the `dkj-marketplace` clone, and no sleep on AC power. `check-robot-machine.ps1` reports a verdict per requirement and never prints the key. The page also says why the robot runs on an API key and never on one person's subscription: Anthropic's terms allow a key used by a company's own people, and rule out a personal plan acting for others.

**Score:** 3

#### Pull Request

robot-machine skill: requirements and a check for a central Claude Code robot PC
