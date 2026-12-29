# A scheduled lifehub run waits for the vault to sync after a wake

**One rule for every unattended lifehub routine** (`agenda-sync`, `inbox-sync`, `task-phases`,
`close-tasks`, `ai-radar`), written once here (#5023). **A scheduled run whose computer booted or
woke less than 15 minutes ago waits until the computer has been awake 15 minutes, then goes on** with its
normal turn (#5133). It never skips on this ground. **Where the vault is synced by its own app, the 15
minutes also count from the start of that app** (#5488).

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

**Why the app's start counts too** (#5488). Obsidian Sync runs inside Obsidian, so while the app is closed
nothing syncs, however long the computer has been awake. Measured in a consumer hub: the computer woke at
09:15, a scheduled run waited until 09:31, Obsidian itself started at 09:31:31, and the run took its turn
at 09:32, about half a minute after the sync could begin.

## The check

**It applies to an unattended, scheduled run only, never to a run the owner starts by hand.** It is the
**first step of the run**, before the settings are read and before anything is written. On Windows the
moment is the latest of two, or of three where the vault's own app syncs it (next section):

```powershell
(Get-CimInstance Win32_OperatingSystem).LastBootUpTime
(Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Power-Troubleshooter'; Id=1} -MaxEvents 1).TimeCreated
```

The first is the last boot, the second the last wake from sleep. **If the latest moment is less than 15
minutes ago, wait** until it is 15 minutes ago, with `Start-Sleep` in chunks of at most 5 minutes
(`Start-Sleep -Seconds 300`, and the remainder last), then go on with the run's normal first steps: the
settings, and the skill's own check of whether another computer already took this turn. That check now
reads a vault the sync has caught up, which is the point of the wait.

## The third moment: the start of the vault's app

**Only for a hub whose store is a vault its own app syncs**, as Obsidian Sync does inside Obsidian. A vault
synced by a separate service (OneDrive or Google Drive, say) syncs without the app: leave this section out
and never start the app for it. Which of the two a hub has is in the consuming repo's own facts, beside the
vault's folder. Where they do not say, leave this section out and say so in one line of the report.

```powershell
$session = (Get-Process -Id $PID).SessionId
(Get-Process Obsidian -ErrorAction SilentlyContinue | Where-Object SessionId -eq $session |
  Sort-Object StartTime | Select-Object -First 1).StartTime
```

- **The app is running**: its start is the third moment. Obsidian runs as several processes, and the
  oldest is the app itself.
- **An app in another Windows session does not count**, which is what the session filter is for: with two
  people signed in, the other account's Obsidian is in the process list too, its start time answers
  "access denied", and it syncs that account's vault.
- **The app is not running**: start it first, with the vault's name (the name of its folder), read the
  start again after a few seconds, and wait from there:

  ```powershell
  $name = '<vault name>'   # single quotes, and a ' in the name doubled
  Start-Process ('obsidian://open?vault=' + [uri]::EscapeDataString($name))
  ```

- **It cannot be started** (the command fails, or there is still no process a minute later): say so in one
  line and go on, after whatever wait the boot or the wake still asks for.

## While it waits

**One line in the report** (the routine's name, which moment was less than 15 minutes ago, and how
long it waits), and nothing else: **not the skill's state or log page, not a hub issue.** The wait is the
rule working, not a finding ([`hub-findings.md`](hub-findings.md)), and a state page touched before the
sync has caught up is exactly what the wait is there to prevent.

## Where the check cannot be read

No shell, a system that is not Windows, or no wake event in the log (an event log that was cleared, a
machine that never slept): **the run says so in one line and goes on**, using whichever of the
sources it could read. A check that cannot be made is not a reason to stop every scheduled run.

## Boundaries

- **This page is about the wake check only.** Where settings come from is
  [`settings-lookup.md`](settings-lookup.md); the closing writes are [`closing-writes.md`](closing-writes.md); what a finding is, and where it is filed, is
  `hub-findings.md`; what each skill reads and writes otherwise stays its own step.
- **The vault lives outside git.** Nothing from a run is copied into a repo file, an issue or a pull
  request.
