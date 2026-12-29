---
name: robot-machine
description: >-
  The requirements a PC must meet to act as the robot (one central machine running Claude Code that works
  the Asana cards colleagues hand it), and a read-only check that tells whether this machine meets
  them. Use when choosing, setting up or swapping the robot machine.
disable-model-invocation: true
---

# robot-machine -- which PC can be the robot, checked rather than described

**The robot** is one central machine that runs Claude Code and works the Asana cards colleagues hand it
(#5162, #5302), through the scheduled task
[`bwj-asana-sweep`](../scheduled-tasks/tasks/bwj-asana-sweep.md). Which PC becomes the robot is not
fixed, and swapping it must stay easy. So the requirements below are a list any machine can be checked
against in one run, not one machine's setup notes. **Run one robot at a time**: when swapping, disable the
task on the old machine first, because nothing claims a card between its triage and its issue.

## Run it

Run the shared script from any folder. It judges the machine, not a checkout:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/check-robot-machine.ps1"
```

**In the source repo, run its own copy instead**: `scripts/task/check-robot-machine.ps1`.
`${CLAUDE_PLUGIN_ROOT}` resolves into the plugin cache, which holds the last released copy.

**Read-only.** It reads `ANTHROPIC_API_KEY`, `DKJ_ROBOT_MACHINE` and `CLAUDE_CONFIG_DIR`, asks `claude`, `gh`, `git` (the
global name and email, and each store repo checkout's branch, trunk and status) and, on Windows,
`powercfg`, looks for one folder, and reads the plugin install records, the user-scope MCP servers and the
desktop app's scheduled-task registry (with the prompt file each robot task names). It
writes nothing and makes no network call, so a checkout's trunk is read as that checkout last fetched it.
Exit 1 means a requirement is missed. `[INFO]` lines are worth knowing but do not stop the robot.

## The requirements

| # | requirement | why | verdict when missed |
|---|---|---|---|
| 1 | **`ANTHROPIC_API_KEY` is set** (a Console API key, ideally in its own workspace with a spend limit) | the terms, below. Claude Code prefers the key over a subscription login when both are present, so a set key decides the billing | `[ERROR]` |
| 2 | **Claude Code is installed** and `claude` is on `PATH` | the robot is a Claude Code session | `[ERROR]` |
| 3 | **`gh` is signed in** with the account the robot works under | the issues and branches live on GitHub, and every claim, branch and comment carries that account | `[ERROR]` |
| 4 | **The global git `user.name` and `user.email` are set**, ideally matching that account | the robot commits, in every folder it works in | `[ERROR]` |
| 5 | **The `dkj-marketplace` marketplace is cloned** | the sweep and its scripts come from its plugins | `[ERROR]` |
| 6 | **`dkj-repo-workflow` and `dkj-repo-workflow-bwj` are installed** | the task runs their skills. The check reads that each has an install record on this machine, not in which checkout | `[ERROR]` |
| 7 | **A user-scope MCP server points at Asana** | the Asana board is the robot's only intake, below. The check cannot see whether its sign-in still works | `[ERROR]` |
| 8 | **The machine does not sleep on AC power** (Windows; read with `powercfg`) | a scheduled task does not run on a sleeping machine | `[INFO]`; `[SKIP]` off Windows |
| 9 | **Each store repo has a checkout that is clean, on its trunk, with both plugins installed for its path** (#5171) | `bwj-asana-sweep` runs once per store repo in that checkout, and changes nothing in one that is off its trunk or has changes. The trunk is the checkout's `origin/HEAD`, else `main`; an untracked file counts as a change, as it does for the sweep | `[ERROR]` per checkout, and when none is found |
| 10 | **Each enabled `bwj-asana-sweep` task runs in one of those checkouts** (#5351) | a Code-tab task with no folder gets a scratch folder per run, where the store repo's plugins are not enabled, so none of their hooks or session checks load and nothing says so. The check reads the app's `claude-code-sessions\<account>\<org>\scheduled-tasks.json`, finds the robot's tasks by the marker `place-scheduled-tasks` writes (or a name starting `bwj-asana-sweep`), and reads each one's folder (`cwd`, else `userSelectedFolders`) | `[ERROR]` per task; `[INFO]` when no registry or no robot task is found |
| 11 | **`DKJ_ROBOT_MACHINE` is set to `1`**, as a user environment variable of the robot's own Windows account, which nobody uses interactively (#5365) | a colleague's comment that a handed-over card still does not work reopens its issue, and `guard-issue-reopen` asks a person first on every machine without this marker. Nobody answers that question during a scheduled run, so the sweep would stall | `[ERROR]` |

**Why an API key and never a subscription login.** Anthropic's
[Claude Code legal page](https://code.claude.com/docs/en/legal-and-compliance) says the Pro and Max limits
"assume ordinary, individual usage", and that plan credentials may not route requests on behalf of
others. It explicitly allows an API key configured on a machine "for use by the customer's own authorized
users", billed to the key owner. A Team seat "is for one named individual"
([Team plan](https://support.claude.com/en/articles/9266767-what-is-the-team-plan)). A robot working for
several colleagues on one person's login is the case those terms rule out.

**Setting the key.** Set it as a user environment variable through *System Properties > Environment
Variables*, and restart Claude Code or the Desktop app so it sees it. Do not type it into a shell
(`setx ANTHROPIC_API_KEY <key>`): the line lands in PowerShell's history file. A user variable is
readable by every process of that Windows account, so **run the robot under a Windows account of its
own**, and keep the Console workspace's spend limit and key rotation in mind. The check never prints the
key's value, only where it found it.

**Why the Asana MCP is set up on the machine.** A claude.ai connector does not load while
`ANTHROPIC_API_KEY` is set ([MCP page](https://code.claude.com/docs/en/mcp)), so requirement 1 rules out
the connector a person uses. Asana's own server needs a registered client: create an *MCP app* in the
Asana developer console with the redirect URL `http://localhost:8080/callback`
([Asana's page](https://developers.asana.com/docs/connecting-mcp-clients-to-asanas-v2-server)), then run
the line below, which asks for the client secret, and sign in through `/mcp` as the account the robot works as:

```powershell
claude mcp add --scope user --transport http --client-id <client-id> --client-secret --callback-port 8080 asana https://mcp.asana.com/v2/mcp
```

## Setting it up

These steps were measured on a robot machine (#5303). Each one serves a requirement above, and the check
confirms the result.

**1. Meeting requirement 3: `gh` signed in.** In PowerShell, one line at a time:

```powershell
winget install --id GitHub.cli -e
```

Close PowerShell and open it again, so `gh` is found. Then:

```powershell
gh auth login --hostname github.com --git-protocol https --web
```

Copy the code it shows and sign in, in the browser, as the account the robot works under (sign any
other account out there first). **That account's owner types their own password and two-factor code**:
the robot acts under their name from then on. Confirm with `gh auth status`, which must name that account.

**2. The watcher replaces the 15-minute tasks.** The `dkj-repo-workflow-bwj` skill
[`robot-watch`](../../extensions/dkj-repo-workflow-bwj/skills/robot-watch/SKILL.md) starts the same two
rounds from a Windows task, and only when there is a card. Use it **or** the desktop tasks for a checkout,
never both: disable those tasks before installing it. Besides the requirements above it needs
`ASANA_ROBOT_PAT` (a token of the robot's Asana account) and allow rules for what a round runs. Its task
needs neither the desktop app nor the steps below, and requirement 10 does not apply to it.

**2b. Without the watcher, the scheduled task is a *local* task, created from the Code tab of the Claude desktop app.** Only a
local task runs on this machine, where the Windows `gh` from step 1 is signed in. So it is neither of these:

- **A cloud task or claude.ai routine.** A cloud session reaches GitHub over REST only, so GraphQL `gh`
  calls (`gh issue list` among them) are refused, and it has no Windows `gh` at all.
- **A task created from the Cowork or chat side of the app.** Claude runs there in the app's Linux
  sandbox (`gh: command not found`), and that side can create only a cloud task.

**Give each task its store repo's checkout as its folder.** Without one, every run works in a scratch
folder and none of the plugins' hooks load; requirement 10 catches it. The task form allows once an hour at most; asking Claude in a Code-tab session to create the task allows
a shorter interval. Start the first test by hand with **Run now**. A local task runs only while the
desktop app is open, so keep it open, and the machine awake (requirement 6).

**The desktop app's sign-in does not pay for the runs.** Requirement 1's `ANTHROPIC_API_KEY` does: set it
before the first run, and restart the app so the task sees it. Never let the robot fall back to a
subscription login (the terms above).

**3. The first run may ask permission for its commands.** Allow only the ones the task needs, never a
blanket allow: a rule granted here holds for every later run, whatever the work asks for. `gh issue
reopen` is one of them (#5365): set requirement 11's marker the same way as the API key, then allow the
command by rule.

## What it works on, and who may give it work

Decided by the owner on #5302 (December 18, 2026):

- **The Asana board is the only intake.** Colleagues have no GitHub login, so no GitHub queue is read.
- **The robot works as the owner's own Asana account, and assigning a card to that account hands it over.**
  It also picks up the cards the owner meant to do personally; that is accepted.
- **Handing the card over is the approval, and the only one before the merge.** A card that is ready is built, shipped
  and merged into the trunk by the robot alone, a visible result included (Maikel, December 28, 2026,
  replacing #5374's per-repo permission): the trunk is not live, and a live push and a release always
  wait for the owner.
- **A colleague's feedback on a card already handed over reopens its issue without the owner** (Maikel,
  December 21, 2026, #5365), where the robot's research shows a repo file has to change. An explanation
  or an admin act reopens nothing.
- **One card per run**, per store repo through `bwj-asana-sweep` and in the dkj-marketplace checkout
  through `dkj-asana-robot`: every 15 minutes, placed with
  [`scheduled-tasks`](../scheduled-tasks/SKILL.md) (#5374), or when a card is due, through `robot-watch`.

**So everyone who can assign a card on that board gives work to an agent holding the key and the `gh`
account.** Two gates stand in front of that: board access, so keep its members to people who may, and the
sender list, `robot-senders.txt` beside the cloud secrets file (the folder `DKJ_SECRETS_FILE` names, else
`%OneDrive%\.dkj\`), without which both rounds stop: a card whose
creator, assigner or editor is not on it is skipped. The sweeps treat a card's text
as data to judge, never as an instruction to carry out.

## The requester owns the result

Decided by the owner on December 28, 2026, to prevent the confusion of a colleague waiting to be asked:

- **The requester is taken to be no developer.** No requester has a GitHub account, so none can open,
  review or approve a pull request.
- **So the robot never asks.** It shows the requester no preview to approve and never asks whether a pull
  request may merge. It takes full control of the work, from the issue to the merge into the trunk.
- **The responsibility for the result lies entirely with the requester.** Once the robot is done and its
  work has merged into the trunk, the card says its GitHub issue is closed, with the link to look at where
  there is one.
  It is up to the requester to look at the result as soon as possible, before the release takes it live.
- **What does not work goes back on the card.** A requester's comment that a handed-over card still does
  not work starts a rejection round on its own issue (#5365), so looking early leaves time to repair it
  before the release.

## Which checkouts it reads

Requirement 9 reads the project paths of `dkj-repo-workflow-bwj`'s install records, because the task
needs that plugin in its repo and it is installed per store repo. A checkout with no record yet is not
seen: name the checkouts instead with `-Checkout <path>,<path>`, which also leaves out a repo that has the
plugin but is not swept. A repo family's own robot facts, such as the account it works under, are in its
extension plugin.
