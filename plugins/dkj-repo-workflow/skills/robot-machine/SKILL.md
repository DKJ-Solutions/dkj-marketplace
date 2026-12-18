---
name: robot-machine
description: >-
  The requirements a PC must meet to act as the robot (one central machine running Claude Code that works
  a queue of GitHub issues colleagues file), and a read-only check that tells whether this machine meets
  them. Use when choosing, setting up or swapping the robot machine.
disable-model-invocation: true
---

# robot-machine -- which PC can be the robot, checked rather than described

**The robot** is one central machine that runs Claude Code and works a queue of GitHub issues colleagues
file, through the existing [`github-issues-sweep`](../github-issues-sweep/SKILL.md) (#5162). Which PC
becomes the robot is not fixed, and swapping it must stay easy. So the requirements below are a list
any machine can be checked against in one run, not one machine's setup notes. The sweep already claims
per `machine:checkout/account` tag, so a replacement robot, or a second one beside it, does not collide
with the first.

## Run it

Run the shared script from any folder. It judges the machine, not a checkout:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/check-robot-machine.ps1"
```

**In the source repo, run its own copy instead**: `scripts/task/check-robot-machine.ps1`.
`${CLAUDE_PLUGIN_ROOT}` resolves into the plugin cache, which holds the last released copy.

**Read-only.** It reads `ANTHROPIC_API_KEY` and `CLAUDE_CONFIG_DIR`, asks `claude`, `gh`, `git` (the
global name and email) and, on Windows, `powercfg`, and looks for one folder. It writes nothing and makes no network call.
Exit 1 means a requirement is missed. `[INFO]` lines are worth knowing but do not stop the robot.

## The requirements

| # | requirement | why | verdict when missed |
|---|---|---|---|
| 1 | **`ANTHROPIC_API_KEY` is set** (a Console API key, ideally in its own workspace with a spend limit) | the terms, below. Claude Code prefers the key over a subscription login when both are present, so a set key decides the billing | `[ERROR]` |
| 2 | **Claude Code is installed** and `claude` is on `PATH` | the robot is a Claude Code session | `[ERROR]` |
| 3 | **`gh` is signed in** with the account the robot works under | the queue lives on GitHub, and every claim, branch and comment carries that account | `[ERROR]` |
| 4 | **The global git `user.name` and `user.email` are set**, ideally matching that account | the robot commits, in every folder it works in | `[ERROR]` |
| 5 | **The `dkj-marketplace` marketplace is cloned** | the sweep and its scripts come from its plugins | `[ERROR]` |
| 6 | **The machine does not sleep on AC power** (Windows; read with `powercfg`) | a scheduled task does not run on a sleeping machine | `[INFO]`; `[SKIP]` off Windows |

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

**2. The scheduled task is a *local* task, created from the Code tab of the Claude desktop app.** Only a
local task runs on this machine, where the Windows `gh` from step 1 is signed in. So it is neither of these:

- **A cloud task or claude.ai routine.** A cloud session reaches GitHub over REST only, so GraphQL `gh`
  calls (`gh issue list` among them) are refused, and it has no Windows `gh` at all.
- **A task created from the Cowork or chat side of the app.** Claude runs there in the app's Linux
  sandbox (`gh: command not found`), and that side can create only a cloud task.

The task form allows once an hour at most; asking Claude in a Code-tab session to create the task allows
a shorter interval. Start the first test by hand with **Run now**. A local task runs only while the
desktop app is open, so keep it open, and the machine awake (requirement 6).

**The desktop app's sign-in does not pay for the runs.** Requirement 1's `ANTHROPIC_API_KEY` does: set it
before the first run, and restart the app so the task sees it. Never let the robot fall back to a
subscription login (the terms above).

**3. The first run may ask permission for its commands.** Allow only the ones the task needs, never a
blanket allow: a rule granted here holds for every later run, whatever the work asks for.

## Not here yet

What the robot works on, and who may give it work, are later steps of the experiment. That covers the
intake route for colleagues, who may approve what, and the prompt the scheduled task runs. This page
grows when they land. A repo family's own robot facts, such as the account it works under, are in its
extension plugin.

**Until the approval step lands, do not point a robot at a live queue.** Anyone who can file an issue
would then give instructions to an agent that holds the key and the `gh` account.
