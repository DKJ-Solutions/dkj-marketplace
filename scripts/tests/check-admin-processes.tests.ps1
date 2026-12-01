<#
.SYNOPSIS
    Tests for scripts/lint/check-admin-processes.ps1 and its -Stop switch (#4657).

.DESCRIPTION
    WHAT IS PINNED. The classification itself (Get-AdminProcessVerdict) has its cases in tidy-lib.tests.ps1;
    this suite is about what the CHECK does with a verdict:

      - without -Stop the output is the old report: a Stop-Process line per finding, nothing stopped;
      - with -Stop every orphan/stale finding is stopped and counted in ONE `[OK] stopped N ...` line;
      - a finding that survives is a `[WARN] ... would not stop` line with its Stop-Process line, and only
        that one -- the ones that went are not repeated;
      - a live process is never counted or touched.

    EVERY RUN IS ON A FIXTURE PROCESS TABLE (-ProcessTableJson), where the check never kills a real process:
    every finding counts as stopped unless -SurvivingPidsForTest lists its pid. The real taskkill path is
    not exercised here, on purpose: a test that kills processes on the machine running the gate is the
    wrong test.

    Dependency-free: no Pester, only PowerShell. Exit 0 if everything passes, 1 on a failure.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Check    = Join-Path $RepoRoot 'scripts\lint\check-admin-processes.ps1'

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Name)
    if ($Expected -eq $Actual) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}

$work = Join-Path ([System.IO.Path]::GetTempPath()) ('check-admin-processes-tests-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $work -Force | Out-Null
try {
    $fixtureHome = Join-Path $work 'home'
    New-Item -ItemType Directory -Path $fixtureHome -Force | Out-Null

    # 41: an orphaned watcher (its server 999 is gone), 80 MB.
    # 42: an orphaned working-tree server (its launcher 4242 is gone), 120 MB.
    # 44: a working-tree server its still-running suite (300, via cmd.exe 200) launched: live, 50 MB.
    $rows = @(
        @{ ProcessId = 41;  ParentProcessId = 1;   Name = 'powershell.exe'; CommandLine = 'powershell -File "C:\r\apps\admin\pages\dev-preview-watch.ps1" -ProcessId 999 -StartTicks 1'; Ticks = 0; WorkingSetMB = 80 },
        @{ ProcessId = 42;  ParentProcessId = 4242; Name = 'powershell.exe'; CommandLine = 'powershell -File "C:\r\x\apps\admin\pages\serve-general-pages.ps1" -Port 50001'; Ticks = 0; WorkingSetMB = 120 },
        @{ ProcessId = 44;  ParentProcessId = 200; Name = 'powershell.exe'; CommandLine = 'powershell -File "C:\r\plugins\dkj-repo-workflow\apps\admin\pages\serve-general-pages.ps1" -Port 50002'; Ticks = 0; WorkingSetMB = 50 },
        @{ ProcessId = 200; ParentProcessId = 300; Name = 'cmd.exe'; CommandLine = 'cmd.exe /c x'; Ticks = 0; WorkingSetMB = 5 },
        @{ ProcessId = 300; ParentProcessId = 1;   Name = 'powershell.exe'; CommandLine = 'powershell -File "C:\r\scripts\tests\some-suite.tests.ps1"'; Ticks = 0; WorkingSetMB = 90 }
    )
    $table = Join-Path $work 'processes.json'
    [System.IO.File]::WriteAllText($table, (ConvertTo-Json -InputObject $rows -Depth 3))

    # In-process, through a splatted hashtable: an [int[]] parameter cannot be bound from a native
    # command line, and the check's `exit 0` ends only the script it is called as.
    function Invoke-Check([hashtable]$Extra = @{}) {
        $out = & $Check -UserHomeOverride $fixtureHome -ProcessTableJson $table @Extra 6>&1
        return [pscustomobject]@{ Code = 0; Text = (@($out | ForEach-Object { [string]$_ }) -join "`n") }
    }

    Write-Host '-- 1. without -Stop: the report, stops nothing --' -ForegroundColor Cyan
    $r = Invoke-Check
    Assert-True ($r.Text -match '2 admin process\(es\) outlived the run that started them, holding about 200 MB') 'two findings, 200 MB'
    Assert-True ($r.Text -match 'Stop-Process -Id 41 -Force') 'the watcher gets its Stop-Process line'
    Assert-True ($r.Text -match 'Stop-Process -Id 42 -Force') 'the server gets its Stop-Process line'
    Assert-True ($r.Text -notmatch 'stopped') 'nothing says it stopped anything'
    Assert-True ($r.Text -notmatch 'pid 44') 'the live server is not named'

    Write-Host '-- 2. -Stop, everything goes --' -ForegroundColor Cyan
    $r = Invoke-Check @{ Stop = $true }
    Assert-True ($r.Text -match '(?m)^\[OK\] stopped 2 leftover admin process\(es\), about 200 MB\.$') 'one [OK] line counts both and their memory'
    Assert-True ($r.Text -notmatch '\[WARN\]') 'no warning'
    Assert-True ($r.Text -notmatch 'Stop-Process') 'no line handed over'
    Assert-True ($r.Text -notmatch 'pid 44') 'the live server is not touched or named'

    Write-Host '-- 3. -Stop, one survives --' -ForegroundColor Cyan
    $r = Invoke-Check @{ Stop = $true; SurvivingPidsForTest = @(42) }
    Assert-True ($r.Text -match '(?m)^\[OK\] stopped 1 leftover admin process\(es\), about 80 MB\.$') 'the one that went is counted'
    Assert-True ($r.Text -match '(?m)^\s+\[WARN\] pid 42, 120 MB -- server from .* would not stop: ') 'the survivor is a [WARN] ... would not stop line'
    Assert-True ($r.Text -match 'Stop-Process -Id 42 -Force') 'and carries its Stop-Process line'
    Assert-True ($r.Text -notmatch 'pid 41') 'the one that went is not repeated'
    Assert-True ($r.Text -notmatch 'Stop-Process -Id 41') 'and has no Stop-Process line'

    Write-Host '-- 4. -Stop, nothing goes --' -ForegroundColor Cyan
    $r = Invoke-Check @{ Stop = $true; SurvivingPidsForTest = @(41, 42) }
    Assert-True ($r.Text -notmatch '\[OK\] stopped') 'no stopped line when nothing stopped'
    Assert-Equal 2 ([regex]::Matches($r.Text, '\[WARN\] pid ')).Count 'both are reported as survivors'

    Write-Host '-- 5. -Stop with nothing to stop --' -ForegroundColor Cyan
    $live = @($rows | Where-Object { $_.ProcessId -in 44, 200, 300 })
    [System.IO.File]::WriteAllText($table, (ConvertTo-Json -InputObject $live -Depth 3))
    $r = Invoke-Check @{ Stop = $true }
    Assert-True ($r.Text -match '\[OK\] no admin process has outlived the run that started it \(1 running as they should\)') 'the quiet line, with the live one counted'
    Assert-True ($r.Text -notmatch 'stopped') 'and nothing stopped'
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host "Passed: $script:pass  Failed: $script:fail"
if ($script:fail -gt 0) { exit 1 }
exit 0
