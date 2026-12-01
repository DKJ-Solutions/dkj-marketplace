<#
.SYNOPSIS
    Name every admin server and dev-preview-watch process on this machine that has outlived the run that
    started it, with its memory and the line that stops it (#3620). Reports; with -Stop it stops them too (#4657).

.DESCRIPTION
    MEASURED OCTOBER 28, 2026 (#3620): a ship-pr killed for low memory mid-gate left 26 admin servers and
    watchers from the suites it was running, about 2.3 GB, and a watcher from plugin 5.34.0 had outlived
    its own server by five hours. That memory is what pushes the next gate into the same kill, and nothing
    reported it. #3625 tied a suite's servers to the suite; this is the reading that names what still got
    through -- a run killed before #3625, a watcher that missed its server's end, a plugin version the
    machine has moved past.

    WHICH PROCESS COUNTS, and why the parent is not the test: Get-AdminProcessVerdict in tidy-lib.ps1.

    ITS TWO CALLERS are admin-processes-sessioncheck.ps1, so a session is told at start, and tidy-machine's
    lane 13, which lists the same thing on demand.

    WITHOUT -Stop IT STOPS NOTHING, and prints the Stop-Process line for the reader. WITH -Stop (#4657) it
    stops every orphan and stale finding, as a process TREE (taskkill /T /F), then checks each pid is gone.
    The owner decided on #4657 that an orphan or stale verdict is proof enough for THESE TWO PROCESS KINDS
    ONLY (admin servers and dev-preview watchers): measured on a consumer, three leftover processes (about
    200 MB) piled up unseen because nobody ran the printed lines. A process is still not a merge proof, so
    tidy-machine's authority split (Dave, September 10, 2026) still governs everything else it touches
    (branches, worktrees, stashes, fixtures). Live and unreadable processes are never touched. Where the
    install register could not be read nothing is called stale, so only orphans are stopped then.

    With -Stop the output is one `[OK] stopped N leftover admin process(es), about X MB.` line for those
    that went, and a `[WARN] pid ... would not stop: <reason>` line with its Stop-Process line for each
    that survived.

    A process whose command line this run cannot read -- another security context, elevated or sandboxed
    -- is counted and said, never judged: "not ours" would be a guess.

    Output markers: [WARN] per finding, [OK] when there is none, [INFO] for the unreadable count. Exit 0
    always: it is advisory, and its callers decide what to make of it.

    Windows only (the process table is CIM). Pure ASCII (repo convention for .ps1).

.PARAMETER UserHomeOverride
    (Fixtures) the home whose ~/.claude holds the install register and the plugin cache.

.PARAMETER ProcessTableJson
    (Fixtures) a JSON file holding the process table to judge instead of this machine's: an array of
    { ProcessId, ParentProcessId, Name, CommandLine, Ticks, WorkingSetMB }.

.PARAMETER Stop
    Stop each orphan and stale finding as a process tree and verify it went (#4657). Without it the check
    only reports. Never touches live or unreadable processes.

.PARAMETER SurvivingPidsForTest
    (Fixtures) with -ProcessTableJson -Stop, no real process is ever killed: every finding counts as
    stopped unless its pid is listed here, in which case it counts as having survived.
#>
[CmdletBinding()]
param(
    [string]$UserHomeOverride = '',
    [string]$ProcessTableJson = '',
    [switch]$Stop,
    [int[]]$SurvivingPidsForTest = @()
)

$ErrorActionPreference = 'Stop'

# NO SOURCE-REPO GUARD, for check-claude-home.ps1's reason: a SessionStart hook runs the released copy, so
# Assert-OwnCopy would refuse it at every session start in the source repo, and nothing this reads is
# repo-relative -- the released copy computes the identical answer.

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\tidy-lib.ps1')

$rows = @()
if ($ProcessTableJson) {
    # Enumerated, because Windows PowerShell 5.1's ConvertFrom-Json hands a JSON array on as ONE object.
    $rows = @((Get-Content -LiteralPath $ProcessTableJson -Raw | ConvertFrom-Json) | ForEach-Object { $_ })
} else {
    if ($env:OS -ne 'Windows_NT') { Write-Host '[OK] not Windows -- there is no admin process to judge here.'; exit 0 }
    try {
        # ONE read of the whole table: the verdict walks parents and checks pids that are not
        # powershell.exe (the cmd.exe a server runs under, the suite that owns a watcher).
        $rows = @(Get-CimInstance -ClassName Win32_Process -Property ProcessId, ParentProcessId, Name, CommandLine, CreationDate, WorkingSetSize -ErrorAction Stop |
            ForEach-Object {
                [pscustomobject]@{
                    ProcessId       = [int]$_.ProcessId
                    ParentProcessId = [int]$_.ParentProcessId
                    Name            = [string]$_.Name
                    CommandLine     = [string]$_.CommandLine
                    Ticks           = $(if ($_.CreationDate) { $_.CreationDate.ToFileTimeUtc() } else { 0 })
                    WorkingSetMB    = [math]::Round(([double]$_.WorkingSetSize) / 1MB)
                }
            })
    } catch {
        Write-Host ('[INFO] the process table could not be read -- nothing judged: ' + (Format-SafeProseToken -Value ([string]$_.Exception.Message)))
        exit 0
    }
}

$table = @{}
foreach ($r in $rows) { $table[[int]$r.ProcessId] = @{ ParentId = [int]$r.ParentProcessId; Name = [string]$r.Name; Ticks = [long]$r.Ticks } }

$userHome = Get-UserClaudeHome -UserHomeOverride $UserHomeOverride
$cacheRoot = if ($userHome) { Join-Path $userHome '.claude\plugins\cache' } else { '' }
$installPaths = @()
$registerRead = $false
if ($userHome) {
    # Only AllRecords is read, which does not depend on the root. It is resolved properly anyway, as
    # check-claude-home.ps1 does and for its reason: every shared script resolves its root dual-context.
    $rootScope = Resolve-CheckRoot -Override ''
    $scopeRoot = if ($rootScope.Path) { $rootScope.Path } else { $PSScriptRoot }
    $install = Get-InstallRecord -RepoRoot $scopeRoot -UserHomeOverride $UserHomeOverride
    if ($install.Exists -and $install.Readable) {
        $installPaths = @(@($install.AllRecords) | ForEach-Object { [string]$_.InstallPath } | Where-Object { $_ })
        $registerRead = $installPaths.Count -gt 0
    }
}

# TWO PASSES: the watchers first, because a suite's server is judged by its watcher (Get-AdminProcessVerdict).
$shells = @($rows | Where-Object { [string]$_.Name -match '^(powershell|pwsh)\.exe$' })
function Get-Verdict($r, [hashtable]$Watchers) {
    Get-AdminProcessVerdict -CommandLine ([string]$r.CommandLine) -ParentId ([int]$r.ParentProcessId) -Processes $table `
        -InstallPaths $installPaths -CacheRoot $cacheRoot -RegisterRead $registerRead `
        -ProcessId ([int]$r.ProcessId) -Ticks ([long]$r.Ticks) -Watchers $Watchers
}
$watchers = @{}
foreach ($r in $shells) {
    $w = Get-Verdict $r @{}
    if ($w.Kind -eq 'watcher' -and $w.Target -gt 0) { $watchers[[int]$w.Target] = $(if ($w.Class -eq 'orphan') { 'orphan' } else { 'live' }) }
}

$findings = @()
$unreadable = 0; $unreadableMB = 0; $live = 0
foreach ($r in $shells) {
    $v = Get-Verdict $r $watchers
    switch ($v.Class) {
        'unreadable' { $unreadable++; $unreadableMB += [double]$r.WorkingSetMB }
        'live'       { $live++ }
        { $_ -in 'orphan', 'stale' } { $findings += [pscustomobject]@{ Pid = [int]$r.ProcessId; Ticks = [long]$r.Ticks; MB = [double]$r.WorkingSetMB; Verdict = $v } }
    }
}

function Stop-AdminProcess([int]$ProcessId, [long]$Ticks) {
    # Returns '' when the pid is gone, otherwise the reason it is not. taskkill /T walks the tree (the
    # cmd.exe a server runs under, anything it spawned), which Stop-Process cannot; it writes to stderr,
    # so its call is bracketed with EAP=Continue, as Stop-NativeProcessTree does. Not dot-sourced from
    # native-capture-lib: that function is internal to a lib this mirrored check does not carry.
    #
    # THE PID IS RE-READ BEFORE THE KILL. Windows reuses pids, and the verdict was formed on a snapshot:
    # a process that ended since then may have handed its pid to an unrelated one, and taskkill /T would
    # take that one's whole tree. So the pid must still carry the creation time the snapshot judged; if it
    # has gone, or now names a different process, the judged one has already ended and nothing is touched.
    try {
        $now = Get-CimInstance -ClassName Win32_Process -Filter "ProcessId = $ProcessId" -Property ProcessId, CreationDate -ErrorAction Stop
    } catch {
        return (Format-SafeProseToken -Value ('its identity could not be re-read before the stop: ' + [string]$_.Exception.Message))
    }
    if (-not $now) { return '' }
    if ($Ticks -le 0 -or -not $now.CreationDate) { return 'its creation time is unreadable, so its identity cannot be confirmed -- not stopped' }
    if ($now.CreationDate.ToFileTimeUtc() -ne $Ticks) { return '' }
    $reason = ''
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $tk = @(& taskkill.exe '/PID' "$ProcessId" '/T' '/F' 2>&1 | ForEach-Object { [string]$_ })
        $reason = (($tk | Where-Object { $_.Trim() } | Select-Object -First 1) -as [string])
    } catch {
        $reason = [string]$_.Exception.Message
    } finally {
        $ErrorActionPreference = $prevEap
    }
    # ONE WAIT BUDGET FOR THE WHOLE RUN, not two seconds per pid: the session hook runs this inside a
    # dispatcher whose timeout covers every session check, and #3620 measured 26 leftovers at once.
    while ($true) {
        if (-not (Get-Process -Id $ProcessId -ErrorAction SilentlyContinue)) { return '' }
        if ($script:StopWaitLeftMs -le 0) { break }
        Start-Sleep -Milliseconds 200
        $script:StopWaitLeftMs -= 200
    }
    if (-not $reason) { $reason = 'still running after taskkill /T /F' }
    return (Format-SafeProseToken -Value $reason)
}

$survivors = @()
$stoppedCount = 0; $stoppedMB = 0
$script:StopWaitLeftMs = 4000
# taskkill /T takes the whole tree below a pid, so a finding that is an ANCESTOR of this run would take
# this run (and the session above it) with it. Read from the same snapshot; bounded against a cycle.
$ownAncestors = @()
$walk = [int]$PID
for ($hop = 0; $hop -lt 64 -and $table.ContainsKey($walk); $hop++) {
    $walk = [int]$table[$walk].ParentId
    if ($walk -le 0 -or $ownAncestors -contains $walk) { break }
    $ownAncestors += $walk
}
if ($Stop -and $findings.Count -gt 0) {
    foreach ($f in $findings) {
        if ($ProcessTableJson) {
            # FIXTURE MODE: never touch a real process; the test says which pids survive.
            $why = $(if ($SurvivingPidsForTest -contains $f.Pid) { 'listed as surviving (fixture)' } else { '' })
        } elseif ($f.Pid -eq $PID) {
            $why = 'this is the checking process itself'
        } elseif ($ownAncestors -contains $f.Pid) {
            $why = 'it is an ancestor of the checking process, so its tree holds this run'
        } else {
            $why = Stop-AdminProcess -ProcessId $f.Pid -Ticks $f.Ticks
        }
        if ($why) { $survivors += [pscustomobject]@{ Finding = $f; Reason = $why } }
        else { $stoppedCount++; $stoppedMB += $f.MB }
    }
}

if ($findings.Count -eq 0) {
    Write-Host "[OK] no admin process has outlived the run that started it ($live running as they should)."
} elseif ($Stop) {
    if ($stoppedCount -gt 0) {
        Write-Host "[OK] stopped $stoppedCount leftover admin process(es), about $([int]$stoppedMB) MB."
    }
    foreach ($s in @($survivors | Sort-Object -Property { $_.Finding.MB } -Descending)) {
        $f = $s.Finding
        Write-Host ("  [WARN] pid {0}, {1} MB -- {2} from {3} would not stop: {4}" -f $f.Pid, [int]$f.MB, $f.Verdict.Kind, $f.Verdict.Where, $s.Reason)
        Write-Host ("         Stop-Process -Id {0} -Force" -f $f.Pid)
    }
} else {
    $total = ($findings | Measure-Object -Property MB -Sum).Sum
    Write-Host "[WARN] $($findings.Count) admin process(es) outlived the run that started them, holding about $([int]$total) MB:"
    foreach ($f in @($findings | Sort-Object -Property MB -Descending)) {
        Write-Host ("  [WARN] pid {0}, {1} MB -- {2} from {3}: {4}" -f $f.Pid, [int]$f.MB, $f.Verdict.Kind, $f.Verdict.Where, $f.Verdict.Reason)
        Write-Host ("         Stop-Process -Id {0} -Force" -f $f.Pid)
    }
    Write-Host '  Stopping one ends nothing a session needs: the next session start brings its own admin back.'
}
if (-not $registerRead) {
    Write-Host '[INFO] the install register could not be read, so no admin process was judged stale by its plugin version.'
}
if ($unreadable -gt 0) {
    Write-Host "[INFO] $unreadable powershell.exe process(es), about $([int]$unreadableMB) MB, run in another security context (elevated, or a sandboxed run) and hide their command line from this one -- not judged."
}
exit 0
