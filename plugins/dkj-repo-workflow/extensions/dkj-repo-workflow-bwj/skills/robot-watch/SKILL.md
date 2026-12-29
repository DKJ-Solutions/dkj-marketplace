---
name: robot-watch
description: >-
  The robot machine's watcher: looks at the Asana board every minute and starts a paid Claude Code round only when there is a card to work. Use to install, check or remove it.
disable-model-invocation: true
---

# robot-watch -- start a round only when there is a card

A Windows scheduled task runs one tick a minute. A tick only reads the board; an idle one costs no
tokens. It **replaces** the desktop app's 15-minute robot tasks
([`bwj-asana-sweep`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/skills/scheduled-tasks/tasks/bwj-asana-sweep.md),
`dkj-asana-robot`) for the same checkouts: **disable those first, never run both.**

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/robot-watch.ps1" -DryRun
```

| parameter | what it does |
|---|---|
| (none) | one tick |
| `-DryRun` | read the board and print what would start; writes and starts nothing |
| `-Status` | print the state and the last log lines |
| `-Install` / `-Uninstall` | register or remove the task `dkj-robot-watch`; with `-DryRun` only print it |
| `-Checkout <path>,<path>` | the checkouts; default: where `dkj-repo-workflow-bwj` is installed |
| `-MaxBudgetUsd <n>` | spend cap per round, default 20 (unmeasured, the pilot sets it) |
| `-MaxRoundsPerDay <n>` | rounds in any 24 hours, default 24; a card gets at most 5 of them (both unmeasured starting values) |
| `-RoundMinutes <n>` | time cap per round, default 110 (unmeasured, the pilot sets it) |

## What it needs

- Everything [`robot-machine`](https://github.com/DKJ-Solutions/dkj-marketplace/blob/main/plugins/dkj-repo-workflow/skills/robot-machine/SKILL.md)
  lists, the user variables `DKJ_ROBOT_MACHINE=1` and `ANTHROPIC_API_KEY` included.
- **`ASANA_ROBOT_PAT`**, a token of the robot's Asana account: a user variable, or a line in the cloud
  secrets file. Never in a repo. The script only reads with it. A round is not handed it, but runs under
  the same Windows account and could read it. An `ASANA_PAT` in the secrets file is loaded into a round by
  the secrets hook.
- **Allow rules for every command and Asana tool a round uses.** A round runs with
  `--permission-mode dontAsk`, which denies the rest without asking. The log's `denied=` counts them.
- The `dkj-marketplace` clone on a release that has this script: the task runs that copy, and the round's
  prompt comes from it.

**Narrow the robot account's allow rules first.** `dontAsk` is only as narrow as they are: a rule for any
script under `scripts/`, or `git push:*`, allows more than it looks.

**Before switching it on**, review `robot-senders.txt` and the board's members: the owner's manual start
disappears, so a card assigned to the robot's account starts a paid round by itself.

## What starts a round

- A card of the robot's account in `1. Todo`, one card per round, highest `Prio-Score` first.
- A card with a `Tracked on GitHub:` link goes to that repo's checkout. A card without one is offered to
  each store checkout in turn, until one claims it.
- A card seen before runs again only on new activity: a person's comment, a change by someone else, or
  moving it back into `1. Todo`.
- New comments on a card in review start one review round per store checkout.
- A failed round is retried after 125 minutes, at most 3 times per checkout; new activity does not
  shorten that wait. A round that ends with permission denials and no claim counts as failed. A round that
  already moved its card out of `1. Todo` is not retried: move the card back.
- A checkout gets a round only on its default branch, with no changes to tracked files and nothing origin
  lacks, and its `scripts/repo-config.ps1` is loaded only then. The log and `-Status` say why it gets none.
  Of two checkouts of one repo the first ready one is used.

## State and log

`%LOCALAPPDATA%\dkj\robot-watch`: `state.json` and `robot-watch.log`, one line per round with its cost. No
card text is kept. A corrupt `state.json` stops the watcher: deleting it offers every card again, which
costs rounds.
