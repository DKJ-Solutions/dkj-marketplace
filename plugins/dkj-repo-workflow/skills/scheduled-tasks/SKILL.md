---
name: scheduled-tasks
description: >-
  Place the team's versioned Claude Code Desktop scheduled tasks on this machine -- the prompts live in
  this skill's tasks/ folder, so they are the same on every owner's machine -- and refresh the copies
  already placed after a plugin update. Use when setting up a scheduled task such as the BWJ Friday
  release prep, when asked to "put the scheduled tasks on this machine" or "update the scheduled
  tasks", in whatever language, and after a release that changed a task prompt. It writes the prompt
  file and prints the schedule and folder to set once in the Desktop app; a dry run unless -Apply.
disable-model-invocation: true
argument-hint: "[task-name]"
---

# scheduled-tasks -- versioned prompts for Desktop scheduled tasks

**A Desktop scheduled task keeps its prompt in one file on one machine**:
`~/.claude/scheduled-tasks/<task-name>/SKILL.md` (under `CLAUDE_CONFIG_DIR` when that is set). Written by
hand there, it is unversioned and drifts between the owners' machines; #4162's first task was tested on
one machine and absent on the other. So the prompts live here, in [`tasks/`](tasks/), and a command
places them (decision on #4162, November 16, 2026).

**Why desktop tasks and not cloud routines.** A desktop task runs on the owner's machine with the local
plugins, PowerShell, `gh` and the live guard, which is the toolchain these tasks call. A cloud routine runs
on a fresh VM without the enabled plugins and without `pwsh`, and its GitHub proxy refuses `gh issue` and
`gh pr` (the cloud documentation, as cited on #4162). So a task that runs this workflow's scripts is a desktop task. Deterministic sweeps stay GitHub
Actions crons.

**What the file can hold, and what it cannot.** Per the
[Desktop scheduled-tasks documentation](https://code.claude.com/docs/en/desktop-scheduled-tasks), the
file holds YAML frontmatter for `name` and `description` and the prompt as its body, and an edit takes
effect on the next run. **The schedule, the working folder and the enabled state are not in the file.**
They live in the Desktop app, set in its Edit form or by asking Claude in a Desktop session. So the command
writes the prompt, prints the schedule and folder, and a person registers a new task once. It never
registers one itself.

## Run it

**In the source repo, run its own copy instead**: `scripts/task/place-scheduled-tasks.ps1`.
`${CLAUDE_PLUGIN_ROOT}` resolves into the plugin cache, which holds the last released copy.

```powershell
# what is placed, what is not, and what a refresh would change (writes nothing)
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/place-scheduled-tasks.ps1"

# refresh every placed copy after a plugin update
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/place-scheduled-tasks.ps1" -Apply

# place one task, under a name of its own per store repo
powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/scripts/task/place-scheduled-tasks.ps1" -Task bwj-release-prep -Name bwj-release-prep-<repo> -Apply
```

Then, for a task placed for the first time, register it in Claude Desktop (**Scheduled -> New task**, or
ask Claude in a Desktop session) under the **same name**, with the schedule and folder the run printed,
and a permission mode that cannot push or publish, because otherwise the prompt is the run's only limit
(`bwj-asana-sweep` is the exception, below).
Registering it may write the app's own prompt over the file, so run the command with `-Apply` once more
afterwards. That run puts the versioned prompt back.

| parameter | what it is for |
|---|---|
| `-Task <name>` | the versioned task to place, by its file name in `tasks/`. Without it the run refreshes every placed copy and lists the tasks placed nowhere |
| `-Name <task-name>` | the Desktop task name, and so the folder, to place `-Task` under. Default: the task's own name. Lowercase kebab-case. A prompt meant for each store repo is placed once per repo, because a Desktop task has one folder |
| `-Apply` | write. Without it nothing is written |

## How a refresh finds its copies

Every placed file ends with a marker line naming the task it came from
(`<!-- placed by dkj-repo-workflow scheduled-tasks: <task> -->`). A run without `-Task` reads every folder under
`scheduled-tasks/`, refreshes each file whose **last line** is a marker naming a task this release ships,
and reports an **orphan** where the marker names one it no longer ships (delete that task in Desktop, and
its folder by hand). A task created in the app without this command carries no such last line and is never
touched.

**A changed copy is kept, not lost.** Where a placed file differs from what the run writes (an edit in the
app, or an older release), the old file is saved beside it as `SKILL.md.previous-<yyyyMMdd-HHmmss>`, so a
second refresh never overwrites the first backup. The versioned prompt
wins: a change worth keeping is made in `tasks/`, through a branch.

## The tasks

| task | schedule | folder | what it does |
|---|---|---|---|
| [`bwj-release-prep`](tasks/bwj-release-prep.md) | Friday 14:07 | each BWJ store repo | runs `prepare-release` read-only on the trunk (in a throwaway worktree when the checkout is busy) and reports the exit code, the flagged items and the runbook path |
| [`bwj-release-prep-monday`](tasks/bwj-release-prep-monday.md) | Monday 08:07 | each BWJ store repo | re-runs it with `-SkipDrift` and names what moved since Friday's runbook |
| [`bwj-asana-sweep`](tasks/bwj-asana-sweep.md) | Every 15 minutes | each BWJ store repo, on the robot machine | takes the top card assigned to the robot's account in `1. Todo`, takes it in or carries it on from where its issue, branch or pull request stands, builds it, merges it into the trunk (a visible result too) and answers on the card. With the column empty it reads the review section for rejections |
| [`dkj-asana-robot`](tasks/dkj-asana-robot.md) | Every 15 minutes | the dkj-marketplace checkout, on the robot machine | the same round for the cards tracked on a dkj-marketplace issue: the inbound checks, then branch, pull request and a merge once every gate is green |
| [`consumer-health-sweep`](tasks/consumer-health-sweep.md) | Monday 07:37 | the dkj-marketplace checkout | reads every registered consumer's plugin lag, CI pins, release cadence, unlabelled issues and red scheduled runs, and reports them; files only what this repo must repair |
| [`machine-upkeep`](tasks/machine-upkeep.md) | Weekdays 07:17 | the dkj-marketplace checkout | runs `update-plugins -AllCheckouts` and `sync-trunk -AllCheckouts`, then `tidy-machine -DryRun`, and reports what each changed, skipped and found |

**No task cuts, tags or pushes to a store's live theme.** Apart from the two robot rounds, none pushes a
branch, and none posts anywhere but this repo's own tracker, where `consumer-health-sweep` files or
comments on a finding whose repair lives here. A release is cut only on a
person's explicit request, so a schedule prepares the release and never performs it. A task file states its own limits in its prompt,
because the prompt is all the run reads.

**The two robot rounds, `bwj-asana-sweep` and `dkj-asana-robot`, are the tasks that build and ship**
(decision on #5302, December 18, 2026; folded from the hand-written robot tasks on #5374).
`dkj-repo-workflow-bwj`'s [`robot-watch`](../../extensions/dkj-repo-workflow-bwj/skills/robot-watch/SKILL.md)
replaces these two tasks: run one or the other, never both. The rounds run on the
[robot machine](../robot-machine/SKILL.md) only, one card per run, and file issues, move cards, push
branches and previews, and merge once the gates pass. **A visible result merges too, without anyone's
look first** (Maikel, December 28, 2026, replacing #5374's per-repo permission): the requester is no
developer, owns the result and looks at it once it has merged
([robot machine](../robot-machine/SKILL.md#the-requester-owns-the-result)); live stays with the release.
So their permission mode must let those commands through, or the run waits on a prompt nobody answers.
Allow the commands they need by rule, never a mode that bypasses permissions: the store repo's live guard
and the safety rules stay in force. **Who may hand the robot work is personal data**, so no prompt carries
it: both rounds read the senders from `robot-senders.txt` beside the cloud secrets file that
`secrets-env-sessioncheck` loads (the folder `DKJ_SECRETS_FILE` names, else `%OneDrive%\.dkj\`; one
e-mail address, or `@domain`, per line; `#` starts a comment), and stop without it. So the list is synced
and private, and a new robot machine has it as soon as its cloud folder syncs; a refresh never touches it. **`@domain` is only as safe as that domain's Asana membership**: a guest or external
collaborator with an address on it passes, so list addresses where a domain is shared. Every 15 minutes is a **Custom** schedule set with the cron expression the run prints, by
asking Claude in a Code-tab session, because the task form allows once an hour at most
([robot machine](../robot-machine/SKILL.md)); stagger the minutes per task (the store rounds run on
`*/15` and `4,19,34,49` today), so two rounds do not start at once.

**`machine-upkeep` changes state only on this machine** (decision on #4201,
November 16, 2026): it updates plugins and fast-forwards trunks, through two commands that each skip a
checkout that is not clean on its trunk, and it runs `tidy-machine` with `-DryRun`, so nothing is
deleted. Its permission mode may let those commands write locally, and still never push or publish.

## Adding a task

A file `tasks/<name>.md`, its name in lowercase kebab-case and matching its `name:` key, with frontmatter
`name`, `description` (starting with a letter or digit, with no `: ` or ` #`, because it is written into
YAML unquoted), and
for the print `schedule` (as the app's presets word it), `cron` (5 fields, local time), `folder` and
`requires` (a plugin the folder must enable), and `permission` only where the task has to push: it replaces
the printed advice to pick a mode that cannot push or publish. Only `name` and `description` reach the placed file. The
prompt states what the run may not do, and reports facts in a few lines.
