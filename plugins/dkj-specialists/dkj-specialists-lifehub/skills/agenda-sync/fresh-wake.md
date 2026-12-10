# A scheduled lifehub run waits for the vault to sync after a wake

**One rule for every unattended lifehub routine** (`agenda-sync`, `inbox-sync`, `task-phases`,
`tasks-to-dossier`, `ai-radar`), written once here (#5023). **A scheduled run whose computer booted or
woke less than 15 minutes ago skips its turn**, and writes nothing, so another computer, or this one on
its next turn, takes it.

## Why

A computer that slept for a day and a half caught up on its missed scheduled tasks when it woke: all four
ran within two minutes, before the vault's sync service had brought the vault up to date. One run wrote a
task card to a folder path from before a folder split the day before (with pre-split links) and so made
a duplicate card, and the skill pages holding last-run state were merged by the sync from two computers'
runs. A run on a stale vault is wrong in ways no later step can see.

## The check

**It applies to an unattended, scheduled run only, never to a run the owner starts by hand.** It is the
**first step of the run**, before the settings are read and before anything is written. On Windows the
moment is the later of two:

```powershell
(Get-CimInstance Win32_OperatingSystem).LastBootUpTime
(Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-Power-Troubleshooter'; Id=1} -MaxEvents 1).TimeCreated
```

The first is the last boot, the second the last wake from sleep. **If the later of them is less than 15
minutes ago, skip.**

## On a skip

**One line in the report** (the routine's name, and that the computer woke less than 15 minutes ago),
and nothing else: **not the skill's state or log page, not a hub issue.** A skip is the rule working, not
a finding ([`hub-findings.md`](hub-findings.md)), and a touched state page is exactly what would make the
next computer think the turn was taken.

## Where the check cannot be read

No shell, a system that is not Windows, or no wake event in the log (an event log that was cleared, a
machine that never slept): **the run says so in one line and goes on**, using whichever of the two
sources it could read. A check that cannot be made is not a reason to stop every scheduled run.

## Boundaries

- **This page is about the wake check only.** Where settings come from is
  [`settings-lookup.md`](settings-lookup.md); what a finding is, and where it is filed, is
  `hub-findings.md`; what each skill reads and writes otherwise stays its own step.
- **The vault lives outside git.** Nothing from a run is copied into a repo file, an issue or a pull
  request.
