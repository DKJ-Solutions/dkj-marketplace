<#
.SYNOPSIS
    Regression tests for scripts/task/check-robot-machine.ps1 (issue #5162): whether this machine meets
    the requirements for acting as the central Claude Code robot.
.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell.
        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/check-robot-machine.tests.ps1
    Every verdict case drives the script through its -FactsFile seam, so the machine's own key, gh,
    git and power settings are never read and the suite gives the same answer on every machine. One
    case runs the real reads and asserts only what holds anywhere: it never prints the key's value,
    and it ends with a summary line. Fixture paths carry $PID (repo convention). Pure ASCII.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Script   = Join-Path $RepoRoot 'scripts\task\check-robot-machine.ps1'
$script:pass  = 0
$script:fail  = 0
$script:files = @()
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}

function New-Facts {
    # A machine that meets every requirement; a case overrides only the fact it is about.
    param([hashtable]$Override = @{})
    $facts = [ordered]@{
        ApiKeyScope      = 'user'
        ClaudeVersion    = '2.1.0 (Claude Code)'
        GhLogin          = 'robot-account'
        GitName          = 'robot-account'
        GitEmail         = 'robot@example.invalid'
        MarketplaceDir   = $true
        IsWindows        = $true
        StandbyAcSeconds = 0
    }
    foreach ($k in $Override.Keys) { $facts[$k] = $Override[$k] }
    $path = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-facts-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6) + '.json')
    $script:files += $path
    [System.IO.File]::WriteAllText($path, ($facts | ConvertTo-Json), $Utf8)
    return $path
}

function Invoke-Check {
    param([string[]]$Extra = @())
    $out = & powershell -NoProfile -ExecutionPolicy Bypass -File $Script @Extra 2>&1
    return [pscustomobject]@{ Exit = $LASTEXITCODE; Text = (@($out) -join "`n") }
}

try {
    Write-Host 'Case 1: a machine that meets every requirement passes'
    $r = Invoke-Check @('-FactsFile', (New-Facts))
    Assert-True ($r.Exit -eq 0) 'exits 0'
    Assert-True ($r.Text -notmatch '\[ERROR\]|\[INFO\]') 'prints no error and no info signal'
    Assert-True (([regex]::Matches($r.Text, '\[OK\]')).Count -eq 6) 'prints one [OK] per requirement (six)'
    Assert-True ($r.Text -match "gh: signed in as 'robot-account'") 'names the GitHub account the robot works under'

    Write-Host 'Case 2: no API key is an error, and the message points away from a subscription'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ ApiKeyScope = '' }))
    Assert-True ($r.Exit -eq 1) 'exits 1'
    Assert-True ($r.Text -match '\[ERROR\] api-key:') 'reports the api-key requirement as an error'
    Assert-True ($r.Text -match 'never on one person''s claude\.ai subscription') 'says why a subscription login is not the route'

    Write-Host 'Case 3: a key set for this run only is still a pass'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ ApiKeyScope = 'process' }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match '\[OK\]\s+api-key: ANTHROPIC_API_KEY is set for this run') 'reports the process scope as met'

    Write-Host 'Case 4: each tooling requirement fails on its own'
    foreach ($case in @(
            @{ Name = 'claude';  Override = @{ ClaudeVersion = '' } },
            @{ Name = 'gh';      Override = @{ GhLogin = '' } },
            @{ Name = 'git';     Override = @{ GitEmail = '' } },
            @{ Name = 'plugins'; Override = @{ MarketplaceDir = $false } })) {
        $r = Invoke-Check @('-FactsFile', (New-Facts $case.Override))
        Assert-True ($r.Exit -eq 1) "$($case.Name): exits 1"
        Assert-True (([regex]::Matches($r.Text, '\[ERROR\]')).Count -eq 1 -and $r.Text -match "\[ERROR\] $($case.Name):") "$($case.Name): is the one error"
    }

    Write-Host 'Case 5: sleep is a signal, never an error'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ StandbyAcSeconds = 1800 }))
    Assert-True ($r.Exit -eq 0) 'a sleeping machine still exits 0'
    Assert-True ($r.Text -match '\[INFO\]\s+sleep: sleeps after 30 minute\(s\)') 'names the timeout in minutes'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ StandbyAcSeconds = -1 }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match '\[INFO\]\s+sleep: the AC sleep timeout could not be read') 'an unreadable timeout is an info signal'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ IsWindows = $false; StandbyAcSeconds = -1 }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match '\[SKIP\]\s+sleep:') 'off Windows the sleep check is skipped'

    Write-Host 'Case 6: the real reads run, and never print the key'
    $saved = $env:ANTHROPIC_API_KEY
    $env:ANTHROPIC_API_KEY = "sk-test-$PID-not-a-real-key"
    try { $r = Invoke-Check }
    finally {
        if ($null -eq $saved) { Remove-Item -LiteralPath Env:\ANTHROPIC_API_KEY -ErrorAction SilentlyContinue }
        else { $env:ANTHROPIC_API_KEY = $saved }
    }
    Assert-True ($r.Exit -in @(0, 1)) 'exits 0 or 1'
    Assert-True ($r.Text -match '\[OK\]\s+api-key: ANTHROPIC_API_KEY is set for this run') 'sees a key set for this run'
    Assert-True ($r.Text -notmatch "sk-test-$PID") 'does not print the key value'
    Assert-True ($r.Text -match 'Summary: \d+ error\(s\), \d+ info signal\(s\)\.') 'ends with the summary line'
}
finally {
    foreach ($f in $script:files) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "check-robot-machine: $script:pass passed, $script:fail failed." -ForegroundColor $(if ($script:fail -gt 0) { 'Red' } else { 'Green' })
exit $(if ($script:fail -gt 0) { 1 } else { 0 })
