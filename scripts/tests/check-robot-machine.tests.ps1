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
        MissingPlugins   = @()
        AsanaMcp         = 'asana'
        RobotMarkerScope = 'user'
        IsWindows        = $true
        StandbyAcSeconds = 0
        Checkouts        = @([ordered]@{ Path = 'C:\robot\store-a'; IsRepo = $true; Branch = 'main'; Trunk = 'main'; Dirty = 0; MissingPlugins = @() })
        RobotTasks       = @([ordered]@{ Name = 'bwj-asana-sweep'; Folder = 'C:\robot\store-a' })
    }
    foreach ($k in $Override.Keys) { $facts[$k] = $Override[$k] }
    $path = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-facts-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6) + '.json')
    $script:files += $path
    [System.IO.File]::WriteAllText($path, ($facts | ConvertTo-Json -Depth 5), $Utf8)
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
    Assert-True (([regex]::Matches($r.Text, '\[OK\]')).Count -eq 11) 'prints one [OK] per requirement (eleven)'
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
            @{ Name = 'plugins'; Override = @{ MarketplaceDir = $false } },
            @{ Name = 'sweep-plugins'; Override = @{ MissingPlugins = @('dkj-repo-workflow-bwj') } },
            @{ Name = 'asana-mcp'; Override = @{ AsanaMcp = '' } },
            @{ Name = 'robot-marker'; Override = @{ RobotMarkerScope = '' } })) {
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

    Write-Host 'Case 7: the plugin and Asana reads, against a configuration folder of their own'
    $cfg = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-config-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    $script:files += $cfg
    New-Item -ItemType Directory -Path (Join-Path $cfg 'plugins') -Force | Out-Null
    $savedCfg = $env:CLAUDE_CONFIG_DIR
    $env:CLAUDE_CONFIG_DIR = $cfg
    try {
        $r = Invoke-Check
        Assert-True ($r.Text -match '\[ERROR\] sweep-plugins: [^\n]*dkj-repo-workflow, dkj-repo-workflow-bwj') 'an empty configuration names both missing plugins'
        Assert-True ($r.Text -match '\[ERROR\] asana-mcp:') 'an empty configuration has no Asana server'

        $record = '[{"scope":"project","projectPath":"C:\\x","installPath":"C:\\y"}]'
        [System.IO.File]::WriteAllText((Join-Path $cfg 'plugins\installed_plugins.json'), "{""version"":2,""plugins"":{""dkj-repo-workflow@dkj-marketplace"":$record}}", $Utf8)
        # The same project path in two casings, which 5.1's ConvertFrom-Json refuses.
        $projects = '"projects":{"C:/Repo":{},"c:/repo":{}}'
        [System.IO.File]::WriteAllText((Join-Path $cfg '.claude.json'), "{$projects,""mcpServers"":{""other"":{""type"":""http"",""url"":""https://example.invalid/mcp""}}}", $Utf8)
        $r = Invoke-Check
        Assert-True ($r.Text -match '\[ERROR\] sweep-plugins: not installed on this machine: dkj-repo-workflow-bwj\.') 'names only the plugin without a record'
        Assert-True ($r.Text -match '\[ERROR\] asana-mcp:') 'a server for something else is not Asana'

        [System.IO.File]::WriteAllText((Join-Path $cfg '.claude.json'), "{$projects,""mcpServers"":{""board"":{""type"":""http"",""url"":""https://mcp.asana.com/v2/mcp""}}}", $Utf8)
        $r = Invoke-Check
        Assert-True ($r.Text -match "\[OK\]\s+asana-mcp: the user-scope server 'board'") 'finds the Asana server by its address, whatever its name'

        [System.IO.File]::WriteAllText((Join-Path $cfg '.claude.json'), '{ not json', $Utf8)
        $r = Invoke-Check
        Assert-True ($r.Text -match '\[ERROR\] asana-mcp:' -and $r.Text -match 'Summary: ') 'an unreadable file is a miss, not a crash'
    }
    finally {
        if ($null -eq $savedCfg) { Remove-Item -LiteralPath Env:\CLAUDE_CONFIG_DIR -ErrorAction SilentlyContinue }
        else { $env:CLAUDE_CONFIG_DIR = $savedCfg }
    }

    Write-Host 'Case 8: each store repo checkout is judged on its own (#5171)'
    $ok = [ordered]@{ Path = 'C:\robot\store-a'; IsRepo = $true; Branch = 'main'; Trunk = 'main'; Dirty = 0; MissingPlugins = @() }
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ Checkouts = @() }))
    Assert-True ($r.Exit -eq 1 -and $r.Text -match '\[ERROR\] checkout: no store repo checkout found') 'no checkout at all is an error'
    foreach ($case in @(
            @{ Name = 'not a repo';   Bad = @{ IsRepo = $false };                 Says = 'not a git checkout' },
            @{ Name = 'off trunk';    Bad = @{ Branch = 'feat/x' };               Says = "on 'feat/x', not on its trunk 'main'" },
            @{ Name = 'detached';     Bad = @{ Branch = '' };                     Says = 'on a detached HEAD' },
            @{ Name = 'dirty';        Bad = @{ Dirty = 2 };                       Says = '2 uncommitted or untracked file' },
            @{ Name = 'unread';       Bad = @{ Dirty = -1 };                      Says = 'status could not be read' },
            @{ Name = 'plugins';      Bad = @{ MissingPlugins = @('dkj-repo-workflow-bwj') }; Says = 'not installed for this path: dkj-repo-workflow-bwj' })) {
        $bad = [ordered]@{ Path = 'C:\robot\store-b' }
        foreach ($k in @('IsRepo', 'Branch', 'Trunk', 'Dirty', 'MissingPlugins')) { $bad[$k] = if ($case.Bad.Contains($k)) { $case.Bad[$k] } else { $ok[$k] } }
        $r = Invoke-Check @('-FactsFile', (New-Facts @{ Checkouts = @($ok, $bad) }))
        Assert-True ($r.Exit -eq 1 -and ([regex]::Matches($r.Text, '\[ERROR\]')).Count -eq 1) "$($case.Name): one error, exit 1"
        Assert-True ($r.Text -match ('\[ERROR\] checkout: C:\\robot\\store-b -- [^\n]*' + [regex]::Escape($case.Says))) "$($case.Name): names the checkout and the reason"
        Assert-True ($r.Text -match '\[OK\]\s+checkout: C:\\robot\\store-a is clean') "$($case.Name): the good checkout still passes"
    }

    Write-Host 'Case 9: the real checkout reads, against a git repo of their own'
    $repo = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-repo-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    $cfg2 = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-config2-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    $script:files += @($repo, $cfg2)
    New-Item -ItemType Directory -Path $repo, (Join-Path $cfg2 'plugins') -Force | Out-Null
    & git -C $repo init -q -b main 2>$null
    & git -C $repo -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m init 2>$null
    $savedCfg = $env:CLAUDE_CONFIG_DIR
    $env:CLAUDE_CONFIG_DIR = $cfg2
    try {
        $r = Invoke-Check @('-Checkout', $repo)
        Assert-True ($r.Text -match '\[ERROR\] checkout: [^\n]*not installed for this path: dkj-repo-workflow, dkj-repo-workflow-bwj') 'a clean checkout with no install record names both plugins'
        Assert-True ($r.Text -notmatch 'not on its trunk|uncommitted') 'a clean checkout on main is clean and on its trunk'

        $esc = $repo -replace '\\', '\\'
        $records = "[{""scope"":""project"",""projectPath"":""$esc"",""installPath"":""C:\\y""}]"
        [System.IO.File]::WriteAllText((Join-Path $cfg2 'plugins\installed_plugins.json'), "{""version"":2,""plugins"":{""dkj-repo-workflow@dkj-marketplace"":$records,""dkj-repo-workflow-bwj@dkj-marketplace"":$records}}", $Utf8)
        $r = Invoke-Check
        Assert-True ($r.Text -match ('\[OK\]\s+checkout: ' + [regex]::Escape($repo) + ' is clean, on its trunk ''main''')) 'without -Checkout the record''s project path is found and passes'

        [System.IO.File]::WriteAllText((Join-Path $repo 'stray.txt'), 'x', $Utf8)
        & git -C $repo checkout -q -b feat/x 2>$null
        $r = Invoke-Check
        Assert-True ($r.Text -match "on 'feat/x', not on its trunk 'main'; it has 1 uncommitted or untracked file") 'a branch and an untracked file are both named'
    }
    finally {
        if ($null -eq $savedCfg) { Remove-Item -LiteralPath Env:\CLAUDE_CONFIG_DIR -ErrorAction SilentlyContinue }
        else { $env:CLAUDE_CONFIG_DIR = $savedCfg }
    }

    Write-Host 'Case 10: each robot task must run in a checkout judged above (#5351)'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ RobotTasks = @([ordered]@{ Name = 'bwj-asana-sweep'; Folder = '' }) }))
    Assert-True ($r.Exit -eq 1 -and ([regex]::Matches($r.Text, '\[ERROR\]')).Count -eq 1) 'no folder: one error, exit 1'
    Assert-True ($r.Text -match "\[ERROR\] robot-task: 'bwj-asana-sweep' has no folder, so each run gets a scratch folder") 'no folder: says why it matters'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ RobotTasks = @([ordered]@{ Name = 'bwj-asana-sweep'; Folder = 'C:\Users\robot\scratch' }) }))
    Assert-True ($r.Exit -eq 1 -and $r.Text -match '\[ERROR\] robot-task: [^\n]*scratch, which is not one of the store repo checkouts') 'a folder that is not a judged checkout is an error'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ RobotTasks = @([ordered]@{ Name = 'bwj-asana-sweep-a'; Folder = 'c:/Robot/Store-A/' }) }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match "\[OK\]\s+robot-task: 'bwj-asana-sweep-a' runs in") 'the folder matches its checkout whatever the slashes and casing'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ RobotTasks = $null }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match '\[INFO\]\s+robot-task: no Claude desktop task registry was found') 'an unread registry is an info signal, never a pass'
    $r = Invoke-Check @('-FactsFile', (New-Facts @{ RobotTasks = @() }))
    Assert-True ($r.Exit -eq 0 -and $r.Text -match '\[INFO\]\s+robot-task: no enabled bwj-asana-sweep task is registered') 'no robot task yet is an info signal'

    Write-Host 'Case 11: the real task registry read, against a desktop-app folder of its own'
    $appData = Join-Path ([System.IO.Path]::GetTempPath()) ("robot-appdata-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    $script:files += $appData
    $sessions = Join-Path $appData 'Packages\Claude_test\LocalCache\Roaming\Claude\claude-code-sessions\acct\org'
    $prompts = Join-Path $appData 'prompts'
    New-Item -ItemType Directory -Path $sessions, $prompts -Force | Out-Null
    $placed = Join-Path $prompts 'SKILL.md'
    [System.IO.File]::WriteAllText($placed, "---`nname: store-b-round`n---`nWork.`n<!-- placed by dkj-repo-workflow scheduled-tasks: bwj-asana-sweep -->`n", $Utf8)
    $other = Join-Path $prompts 'OTHER.md'
    [System.IO.File]::WriteAllText($other, "---`nname: upkeep`n---`nWork.`n<!-- placed by dkj-repo-workflow scheduled-tasks: machine-upkeep -->`n", $Utf8)
    $storeB = 'C:\robot-test-' + $PID + '\store-b'
    $registry = [ordered]@{ scheduledTasks = @(
            [ordered]@{ name = 'bwj-asana-sweep-store-a'; filePath = ''; enabled = $true },
            [ordered]@{ name = 'store-b-round'; filePath = $placed; enabled = $true; userSelectedFolders = @($storeB) },
            [ordered]@{ name = 'bwj-asana-sweep-cwd'; cwd = $storeB; userSelectedFolders = @('C:\elsewhere') },
            [ordered]@{ name = 'bwj-asana-sweep-unc'; filePath = '\\host.invalid\share\SKILL.md'; enabled = $true; cwd = 'C:\elsewhere' },
            [ordered]@{ name = 'bwj-asana-sweep-old'; enabled = $false },
            [ordered]@{ name = 'upkeep'; filePath = $other; enabled = $true }
        ); recordedSkips = @{} }
    [System.IO.File]::WriteAllText((Join-Path $sessions 'scheduled-tasks.json'), ($registry | ConvertTo-Json -Depth 5), $Utf8)
    $savedLocal = $env:LOCALAPPDATA
    $savedRoaming = $env:APPDATA
    $env:LOCALAPPDATA = $appData
    $env:APPDATA = Join-Path $appData 'roaming-none'
    try {
        $r = Invoke-Check @('-Checkout', $storeB)
        Assert-True ($r.Text -match "\[ERROR\] robot-task: 'bwj-asana-sweep-store-a' has no folder") 'a task found by its name, with no folder, is an error'
        Assert-True ($r.Text -match "\[OK\]\s+robot-task: 'store-b-round' runs in") 'a task found by its placed marker reads its folder from userSelectedFolders'
        Assert-True ($r.Text -match "\[OK\]\s+robot-task: 'bwj-asana-sweep-cwd' runs in") 'cwd wins over userSelectedFolders, and a task without enabled counts as enabled'
        Assert-True ($r.Text -notmatch "bwj-asana-sweep-old|'upkeep'") 'a disabled robot task and another task are left alone'

        # A task named for another purpose, whose prompt path is a network share: never opened, so not ours.
        $registry.scheduledTasks = @([ordered]@{ name = 'other-round'; filePath = '\\host.invalid\share\SKILL.md'; enabled = $true; cwd = 'C:\elsewhere' })
        [System.IO.File]::WriteAllText((Join-Path $sessions 'scheduled-tasks.json'), ($registry | ConvertTo-Json -Depth 5), $Utf8)
        $r = Invoke-Check @('-Checkout', $storeB)
        Assert-True ($r.Text -match '\[INFO\]\s+robot-task: no enabled bwj-asana-sweep task') 'a network prompt path is not read, so the task is not taken for the robot'
    }
    finally {
        $env:LOCALAPPDATA = $savedLocal
        $env:APPDATA = $savedRoaming
    }
}
finally {
    foreach ($f in $script:files) { Remove-Item -LiteralPath $f -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "check-robot-machine: $script:pass passed, $script:fail failed." -ForegroundColor $(if ($script:fail -gt 0) { 'Red' } else { 'Green' })
exit $(if ($script:fail -gt 0) { 1 } else { 0 })
