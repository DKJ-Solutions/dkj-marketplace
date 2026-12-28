# A scheduled lifehub run waits for the vault to sync after a wake

**One rule for every unattended lifehub routine** (`agenda-sync`, `inbox-sync`, `task-phases`,
`close-tasks`, `ai-radar`), written once here (#5023). **A scheduled run whose computer booted or
woke less than 15 minutes ago waits until the computer has been awake 15 minutes, then goes on** with its
normal turn (#5133). It never skips on this ground.

## Why

A computer that slept for a day and a half caught up on its missed scheduled tasks when it woke: all four
ran within two minutes, before the vault's sync service had brought the vault up to date. One run wrote a
task card to a folder path from before a folder split the day before (with pre-split links) and so made
a duplicate card, and the skill pages holding last-run state were merged by the sync from two computers'
runs. A run on a stale vault is wrong in ways no later step can see.

**Why it waits rather than skips** (#5133). The rule first skipped the turn. But a scheduled task that was
missed while the computer slept fires as soon as the computer wakes, so it lands inside the 15 minutes
every time, and a skip has no retry that day. Measured in a consumer hub: all five scheduled tasks ran on
the day the skip landed and none ran in the five days after. Waiting gives the sync its 15 minutes and
still takes the turn.

## The check

**It applies to an unattended, scheduled run only, never to a run the owner starts by hand.** It is the
**first step of the run**, before the settings are read and before anything is written. On Windows the
moment is the later of two:

```powershell
(Get-CimInstance Win32_OperatingSystem).LastBootUpTime
(Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Power-Troubleshooter'; Id=1} -MaxEvents 1).TimeCreated
```

The first is the last boot, the second the last wake from sleep. **If the later of them is less than 15
minutes ago, wait** until it is 15 minutes ago, with `Start-Sleep` in chunks of at most 5 minutes
(`Start-Sleep -Seconds 300`, and the remainder last), then go on with the run's normal first steps: the
settings, and the skill's own check of whether another computer already took this turn. That check now
reads a vault the sync has caught up, which is the point of the wait.

## While it waits

**One line in the report** (the routine's name, that the computer woke less than 15 minutes ago, and how
long it waits), and nothing else: **not the skill's state or log page, not a hub issue.** The wait is the
rule working, not a finding ([`hub-findings.md`](hub-findings.md)), and a state page touched before the
sync has caught up is exactly what the wait is there to prevent.

## Where the check cannot be read

No shell, a system that is not Windows, or no wake event in the log (an event log that was cleared, a
machine that never slept): **the run says so in one line and goes on**, using whichever of the two
sources it could read. A check that cannot be made is not a reason to stop every scheduled run.

## Boundaries

- **This page is about the wake check only.** Where settings come from is
  [`settings-lookup.md`](settings-lookup.md); the closing writes are [`closing-writes.md`](closing-writes.md); what a finding is, and where it is filed, is
  `hub-findings.md`; what each skill reads and writes otherwise stays its own step.
- **The vault lives outside git.** Nothing from a run is copied into a repo file, an issue or a pull
  request.
