<#
.SYNOPSIS
    Regression tests for the robot watcher (#5481) -- scripts/lib/robot-watch-rules.ps1 and
    scripts/task/robot-watch.ps1 of the BWJ extension. Dependency-free: no network, no claude, no
    Task Scheduler.

.DESCRIPTION
        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/bwj-robot-watch.tests.ps1

    The Asana reader, the checkout check, the round runner and the clock are injected. The one real
    process run is a fake claude.cmd in a temp folder. No GID here is a real one.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot   = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$PolicyRoot = Join-Path $RepoRoot 'plugins\dkj-repo-workflow'
$ExtRoot    = Join-Path $PolicyRoot 'extensions\dkj-repo-workflow-bwj'
$LibPath    = Join-Path $ExtRoot 'scripts\lib\robot-watch-rules.ps1'
$ScriptPath = Join-Path $ExtRoot 'scripts\task\robot-watch.ps1'
$Fixture    = Join-Path ([System.IO.Path]::GetTempPath()) "bwj-robot-watch-$PID-$([guid]::NewGuid().ToString('n'))"

$script:pass = 0
$script:fail = 0
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}
function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -ceq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}

Write-Host ''
Write-Host 'The robot watcher (#5481)' -ForegroundColor Cyan
Assert-True (Test-Path -LiteralPath $ScriptPath) 'the extension ships scripts/task/robot-watch.ps1'
Assert-True (Test-Path -LiteralPath (Join-Path $ExtRoot 'skills\robot-watch\SKILL.md')) 'and the skill that carries it'
. $LibPath
. (Join-Path $PolicyRoot 'scripts\lib\native-capture-lib.ps1')

# --- the fake board -----------------------------------------------------------------------------------
$Me = '900'
$Other = '901'
$Dash = [string][char]0x2014
$Claim = "$Dash Claude Code automation $([char]::ConvertFromUtf32(0x1F916)) by dev-a`n`nRobot has started"
$script:now = [datetime]::SpecifyKind([datetime]'2026-01-01T10:00:00', 'Utc')
$script:cards = [ordered]@{}
$script:runs = @()
$script:behaviour = { param($Info, $Gid) Add-Story $Gid -Text $Claim }
$script:exit = 0
$script:out = '{"total_cost_usd":0.5,"is_error":false}'
$script:max = 24
$script:notReady = @{}

function Get-Stamp([datetime]$At) { $At.ToString('yyyy-MM-ddTHH:mm:ss.fffZ') }
function Add-Card {
    param([string]$Gid, [string]$Notes = '', [string]$Column = 'todo', $Score = $null)
    $script:cards[$Gid] = @{ Column = $Column; Notes = $Notes; Score = $Score; Modified = (Get-Stamp $script:now); Stories = @() }
}
function Add-Story {
    param([string]$Gid, [string]$By = $Me, [string]$Text = '', [string]$Subtype = 'comment_added', [string]$Into = '')
    $script:now = $script:now.AddSeconds(30)
    $c = $script:cards[$Gid]
    $c.Stories += [pscustomobject]@{
        created_at = (Get-Stamp $script:now); created_by = [pscustomobject]@{ gid = $By }
        type = $(if ($Subtype -eq 'comment_added') { 'comment' } else { 'system' }); resource_subtype = $Subtype
        text = $Text; new_section = [pscustomobject]@{ name = $Into }
    }
    $c.Modified = Get-Stamp $script:now
}
$Get = {
    param($Uri)
    if ($Uri -match '/users/me') { return [pscustomobject]@{ data = [pscustomobject]@{ gid = $Me } } }
    if ($Uri -match '/projects/\d+/sections') {
        return [pscustomobject]@{ data = @(
                [pscustomobject]@{ gid = '1'; name = '1. Todo' }, [pscustomobject]@{ gid = '2'; name = '2. In Progress' },
                [pscustomobject]@{ gid = '3'; name = '3. Waiting for review' }) }
    }
    if ($Uri -match '/sections/(\d+)/tasks') {
        $column = if ($Matches[1] -eq '1') { 'todo' } else { 'review' }
        return [pscustomobject]@{ data = @(foreach ($gid in $script:cards.Keys) {
                    $c = $script:cards[$gid]
                    if ($c.Column -ne $column) { continue }
                    [pscustomobject]@{ gid = $gid; completed = $false; assignee = [pscustomobject]@{ gid = $Me }
                        modified_at = $c.Modified; notes = $c.Notes; name = 'CARDNAME'
                        custom_fields = @([pscustomobject]@{ name = 'Prio-Score'; number_value = $c.Score }) }
                }); next_page = $null }
    }
    if ($Uri -match '/tasks/(\d+)/stories') { return [pscustomobject]@{ data = @($script:cards[$Matches[1]].Stories) } }
    throw "unexpected read: $Uri"
}
$Ready = { param($Info) [string]$script:notReady[$Info.Path] }
$Run = {
    param($Info, $Kind, $Gid)
    $script:runs += "$($Info.Path):${Kind}:$Gid"
    $script:now = $script:now.AddSeconds(30)
    & $script:behaviour $Info $Gid
    $script:now = $script:now.AddMinutes(5)
    [pscustomobject]@{ ExitCode = $script:exit; TimedOut = $false; Out = $script:out }
}
$Clock = { $script:now }
function New-Checkout($Path, $Slug) { [pscustomobject]@{ Path = $Path; Slug = $Slug; Board = '100'; ReviewCode = '3'; Trunk = 'main' } }
$Checkouts = @((New-Checkout 'dkj' 'DKJ-Solutions/dkj-marketplace'), (New-Checkout 'storeA' 'acme/store-a'), (New-Checkout 'storeB' 'acme/store-b'))

function Reset-Board {
    $script:cards = [ordered]@{}; $script:runs = @(); $script:exit = 0; $script:notReady = @{}; $script:max = 24
    $script:out = '{"total_cost_usd":0.5,"is_error":false}'
    $script:behaviour = { param($Info, $Gid) Add-Story $Gid -Text $Claim }
    $script:dir = Join-Path $Fixture ([guid]::NewGuid().ToString('n'))
    [void](New-Item -ItemType Directory -Path $script:dir -Force)
}
function Step-Tick {
    param([int]$Times = 1, [switch]$DryRun)
    for ($i = 0; $i -lt $Times; $i++) {
        $script:now = $script:now.AddMinutes(1)
        Invoke-RobotTick -StateDir $script:dir -Checkouts $Checkouts -Get $Get -GetReadiness $Ready -Run $Run -Clock $Clock -MaxRoundsPerDay $script:max -DryRun:$DryRun
    }
}
function Get-Log { $p = Join-Path $script:dir 'robot-watch.log'; if (Test-Path -LiteralPath $p) { [System.IO.File]::ReadAllText($p) } else { '' } }
function Get-Ran { $script:runs -join ' ' }
$TrackedA = 'Tracked on GitHub: https://github.com/ACME/Store-A/issues/7'
$Silent = { param($Info, $Gid) }

try {
    Write-Host '-- an empty board, a new card, a skipped card'
    Reset-Board
    Step-Tick 3 | Out-Null
    Assert-Equal '' (Get-Ran) 'an empty board starts nothing'
    $stateFile = Join-Path $script:dir 'state.json'
    [System.IO.File]::SetLastWriteTimeUtc($stateFile, [datetime]'2000-01-01')
    Step-Tick 2 | Out-Null
    Assert-True ((Get-Log) -eq '' -and [System.IO.File]::GetLastWriteTimeUtc($stateFile).Year -lt 2001) 'and an idle tick writes nothing once the boards are remembered'
    Add-Card '11' 'SECRETNOTE'
    $printed = @(Step-Tick 4)
    Assert-Equal 'storeA:todo:11' (Get-Ran) 'a new card starts exactly one round'
    Assert-True ((Get-Log) -match 'round card=11 checkout=storeA kind=todo exit=0 ok=yes claimed=yes minutes=\d+ cost_usd=0\.50') 'the round is logged with its claim and cost'
    $kept = (Get-Log) + [System.IO.File]::ReadAllText((Join-Path $script:dir 'state.json')) + ($printed -join '')
    Assert-True ($kept -notmatch 'SECRETNOTE|CARDNAME|Robot has') 'no card text in the log, the state or the output'

    Reset-Board; $script:behaviour = $Silent
    Add-Card '12' $TrackedA
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeA:todo:12' (Get-Ran) 'a skipped tracked card starts exactly one round, and none on later ticks'

    Write-Host '-- what arms a card again'
    Add-Story '12' -Text $Claim
    Add-Story '12' -Text "$Dash Claude Code automation x`n`nGitHub issue (a/b#1) is closed: this Asana task is now in review."
    Add-Story '12' -Text 'Robot finished on PC'
    Add-Story '12' -By $Other -Text "$Dash Claude Code automation x`n`nGitHub issue (a/b#1) is created: now in progress."
    Add-Story '12' -Subtype 'section_changed' -Into '3. Waiting for review' -Text 'moved'
    Add-Story '12' -Subtype 'enum_custom_field_changed'
    Step-Tick 2 | Out-Null
    Assert-Equal 1 $script:runs.Count 'the robot''s own comments and system stories do not arm it'
    Add-Story '12' -By $Other -Text 'It does not work yet'
    Step-Tick 3 | Out-Null
    Assert-Equal 2 $script:runs.Count 'a colleague''s comment arms it once'
    Add-Story '12' -Text 'My own remark'
    Step-Tick 3 | Out-Null
    Assert-Equal 3 $script:runs.Count 'a person''s comment under the robot''s account arms it too'
    $script:now = $script:now.AddMinutes(10)
    Add-Story '12' -Subtype 'section_changed' -Into '1. Todo'
    Step-Tick 3 | Out-Null
    Assert-Equal 4 $script:runs.Count 'so does moving it back into 1. Todo after the round'

    Reset-Board
    $script:behaviour = { param($Info, $Gid) Add-Story $Gid -Text $Claim; if ($script:runs.Count -eq 1) { Add-Story $Gid -By $Other -Text 'one more thing' }; Add-Story $Gid -Subtype 'section_changed' -Into '1. Todo' }
    Add-Card '13' $TrackedA
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeA:todo:13 storeA:todo:13' (Get-Ran) 'a comment posted during the round arms it again, the round''s own moves do not'

    Write-Host '-- order and routing'
    Reset-Board
    Add-Card '21' $TrackedA
    Add-Card '22' $TrackedA -Score 5
    Add-Card '23' $TrackedA -Score 9
    Step-Tick 1 | Out-Null
    Assert-Equal 'storeA:todo:23' (Get-Ran) 'one round per tick, the highest score first'
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeA:todo:23 storeA:todo:22 storeA:todo:21' (Get-Ran) 'then the rest in turn, a card without a score last'

    Reset-Board
    Add-Card '31' 'Tracked on GitHub: https://github.com/acme/store-b/issues/1'
    Add-Card '32' 'Tracked on GitHub: https://github.com/someone/else/issues/1'
    Add-Card '33' 'Tracked on GitHub: https://github.com/DKJ-Solutions/dkj-marketplace/issues/1'
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeB:todo:31 dkj:todo:33' (Get-Ran) 'a tracked card goes to its repo alone, a foreign one nowhere'

    Reset-Board; $script:behaviour = $Silent
    Add-Card '34'
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeA:todo:34 storeB:todo:34' (Get-Ran) 'an untracked card is offered to each store in turn, never to dkj-marketplace'
    Reset-Board
    Add-Card '35'
    Step-Tick 3 | Out-Null
    Assert-Equal 'storeA:todo:35' (Get-Ran) 'and to no second store once the first left a robot comment'

    Write-Host '-- failure'
    Reset-Board; $script:behaviour = $Silent; $script:exit = 1
    Add-Card '41' $TrackedA
    Step-Tick 3 | Out-Null
    Assert-Equal 1 $script:runs.Count 'a failed round is not started again at once'
    $script:now = $script:now.AddMinutes(100); Step-Tick 1 | Out-Null
    Assert-Equal 1 $script:runs.Count 'nor within 125 minutes'
    foreach ($i in 1..4) { $script:now = $script:now.AddMinutes(130); Step-Tick 1 | Out-Null }
    Assert-Equal 3 $script:runs.Count 'at most three attempts'
    $script:exit = 0
    Add-Story '41' -By $Other -Text 'try again please'
    Step-Tick 2 | Out-Null
    Assert-Equal 4 $script:runs.Count 'new activity gives it a fresh set'

    Write-Host '-- a checkout that is not ready'
    Reset-Board
    Add-Card '51' $TrackedA
    $script:notReady['storeA'] = 'it has changes to tracked files'
    Step-Tick 3 | Out-Null
    Assert-Equal '' (Get-Ran) 'a dirty or off-trunk checkout starts nothing'
    Assert-Equal 1 @([regex]::Matches((Get-Log), 'not ready')).Count 'logged once, not every minute'
    $script:notReady = @{}
    Step-Tick 2 | Out-Null
    Assert-Equal 'storeA:todo:51' (Get-Ran) 'the card was not marked judged: it runs once the checkout is ready'

    Write-Host '-- the review section'
    Reset-Board
    Add-Card '61' -Column 'review'
    Add-Card '62' $TrackedA -Column 'review'
    Add-Story '62' -By $Other -Text 'old remark'
    Add-Story '62' -Text $Claim
    Step-Tick 3 | Out-Null
    Assert-Equal '' (Get-Ran) 'first sight of an answered review card starts nothing'
    Add-Story '61' -By $Other -Subtype 'section_changed' -Into '3. Waiting for review'
    Step-Tick 2 | Out-Null
    Assert-Equal '' (Get-Ran) 'nor does a move there'
    Add-Story '61' -By $Other -Text 'still broken'
    Add-Story '62' -By $Other -Text 'still broken'
    $script:behaviour = $Silent
    Step-Tick 4 | Out-Null
    Assert-Equal 'storeA:review:61 storeB:review:61' (($script:runs | Sort-Object) -join ' ') 'one review round per checkout takes all its waiting cards'
    Reset-Board
    Add-Card '63' $TrackedA -Column 'review'
    Add-Story '63' -Text $Claim
    Add-Story '63' -By $Other -Text 'does not work'
    Add-Card '64' $TrackedA
    Step-Tick 1 | Out-Null
    Assert-Equal 'storeA:todo:64' (Get-Ran) 'a due Todo card goes before a review round'
    Step-Tick 2 | Out-Null
    Assert-Equal 'storeA:todo:64 storeA:review:63' (Get-Ran) 'first sight with an unanswered comment starts one review round'

    Write-Host '-- the caps'
    Reset-Board; $script:max = 2; $script:behaviour = $Silent
    Add-Card '101' $TrackedA; Add-Card '102' $TrackedA; Add-Card '103' $TrackedA
    Step-Tick 6 | Out-Null
    Assert-Equal 'storeA:todo:101 storeA:todo:102' (Get-Ran) 'no more rounds than the daily cap'
    Assert-Equal 1 @([regex]::Matches((Get-Log), 'cap: 2 rounds')).Count 'the cap is logged once'
    $script:now = $script:now.AddHours(25); Step-Tick 1 | Out-Null
    Assert-Equal 'storeA:todo:101 storeA:todo:102 storeA:todo:103' (Get-Ran) 'the card waited, and runs once the window has passed'

    Reset-Board; $script:behaviour = $Silent
    Add-Card '104' $TrackedA
    foreach ($i in 1..8) { Step-Tick 2 | Out-Null; Add-Story '104' -By $Other -Text "again $i" }
    Assert-Equal 5 $script:runs.Count 'activity never resets the cap of five rounds per card'
    Assert-Equal 1 @([regex]::Matches((Get-Log), 'cap: card 104')).Count 'logged once'

    Reset-Board; $script:behaviour = { param($Info, $Gid) throw 'no claude' }
    Add-Card '105' $TrackedA
    Step-Tick 1 | Out-Null
    Assert-Equal 1 @((Read-RobotState -StateDir $script:dir).rounds).Count 'a round is counted before the child runs'

    Write-Host '-- denials, the retry wait, the third failure'
    Reset-Board; $script:behaviour = $Silent; $script:out = '{"permission_denials":[{"tool_name":"Bash"}]}'
    Add-Card '111' $TrackedA
    Step-Tick 3 | Out-Null
    Assert-True ((Get-Log) -match 'exit=0 ok=no claimed=no .*denied=1') 'denials and no claim is a failed round'
    $script:now = $script:now.AddMinutes(130); Step-Tick 1 | Out-Null
    Assert-Equal 2 $script:runs.Count 'and it is retried'
    Reset-Board; $script:out = '{"permission_denials":[{"tool_name":"Bash"}]}'
    Add-Card '112' $TrackedA
    Step-Tick 3 | Out-Null
    Assert-True ($script:runs.Count -eq 1 -and (Get-Log) -match 'ok=yes claimed=yes') 'with a claim the round did something'

    Reset-Board; $script:behaviour = $Silent; $script:exit = 1
    Add-Card '113' $TrackedA
    Step-Tick 1 | Out-Null
    Add-Story '113' -By $Other -Text 'hurry up'
    Step-Tick 3 | Out-Null
    Assert-Equal 1 $script:runs.Count 'new activity does not clear the retry wait'
    $script:now = $script:now.AddMinutes(126); Step-Tick 1 | Out-Null
    Assert-Equal 2 $script:runs.Count 'after it the card runs'

    Reset-Board; $script:behaviour = $Silent; $script:exit = 1
    Add-Card '114'
    foreach ($i in 1..4) { Step-Tick 1 | Out-Null; $script:now = $script:now.AddMinutes(130) }
    Assert-Equal 'storeA:todo:114 storeA:todo:114 storeA:todo:114 storeB:todo:114' (Get-Ran) 'three failures in one checkout, then the next store'
    Reset-Board; $script:exit = 1
    Add-Card '115'
    foreach ($i in 1..5) { Step-Tick 1 | Out-Null; $script:now = $script:now.AddMinutes(130) }
    Assert-Equal 'storeA:todo:115 storeA:todo:115 storeA:todo:115' (Get-Ran) 'a claimed card is never offered to another store'

    Write-Host '-- unavailable and doubled checkouts'
    $normal = $Checkouts
    Reset-Board; $script:behaviour = $Silent
    $Checkouts = @($normal[0], $normal[1], (New-Checkout 'storeB' 'acme/store-b'))
    $Checkouts[2].Board = ''; $script:notReady['storeB'] = 'it is not on main'
    Add-Card '121'
    Step-Tick 3 | Out-Null
    Assert-Equal 'storeA:todo:121' (Get-Ran) 'an untracked card goes to the ready store'
    Assert-Equal 'todo' (Read-RobotState -StateDir $script:dir).cards['121'].pending 'and stays pending for the store that never had it'
    $Checkouts = $normal; $script:notReady = @{}
    Step-Tick 2 | Out-Null
    Assert-Equal 'storeA:todo:121 storeB:todo:121' (Get-Ran) 'which gets it once ready'
    $Checkouts = @($normal[0], $normal[1], (New-Checkout 'storeB' 'acme/store-b'))
    $Checkouts[2].Board = ''; $Checkouts[2].Slug = ''; $script:notReady['storeB'] = 'it is not on main'
    Add-Card '122' 'Tracked on GitHub: https://github.com/acme/store-b/issues/2'
    Step-Tick 2 | Out-Null
    Assert-Equal '100' (Read-RobotState -StateDir $script:dir).boards['storeB'].board 'the last known board is kept'
    Assert-Equal 2 $script:runs.Count 'no round in an unavailable checkout'
    Assert-True (-not (Read-RobotState -StateDir $script:dir).cards.ContainsKey('122')) 'and its card is left untouched'

    Reset-Board; $script:behaviour = $Silent
    $Checkouts = @((New-Checkout 'feature' 'acme/store-a'), (New-Checkout 'real' 'acme/store-a'))
    $script:notReady['feature'] = 'it is not on main'
    Add-Card '123'
    Step-Tick 3 | Out-Null
    Assert-Equal 'real:todo:123' (Get-Ran) 'the first ready checkout of a repo is used, and the repo is offered once'
    $Checkouts = $normal

    Write-Host '-- whose comment'
    $story = { param($By, $Text, $Min) ConvertFrom-RobotStory -Me $Me -Story ([pscustomobject]@{ created_at = "2026-01-01T10:$($Min):00.000Z"; created_by = [pscustomobject]@{ gid = $By }; type = 'comment'; resource_subtype = 'comment_added'; text = $Text }) }
    $ci = "$Dash Claude Code automation x`n`nGitHub issue (a/b#1) is closed: now in review."
    Assert-True (-not (Test-RobotCommentSince -Stories @(& $story $Other $ci '05') -Since '2026-01-01T10:00:00Z' -Me $Me)) 'another account''s comment is not the claim'
    Assert-True (Test-RobotCommentSince -Stories @(& $story $Me $Claim '05') -Since '2026-01-01T10:00:00Z' -Me $Me) 'the robot''s own is'
    $seen = @((& $story $Me $Claim '01'), (& $story '902' 'still broken' '02'), (& $story $Other $ci '03'))
    Assert-True (Test-RobotUnansweredComment -Stories $seen -Me $Me) 'a CI comment does not hide an unanswered one'
    Assert-True (-not (Test-RobotUnansweredComment -Stories @((& $story $Me $Claim '01'), (& $story $Other $ci '03')) -Me $Me)) 'and alone arms nothing'

    Write-Host '-- dry run, lock, state, preconditions'
    Reset-Board
    Add-Card '71' $TrackedA
    $dry = @(Step-Tick -DryRun) -join "`n"
    Assert-True ($dry -match 'would start: todo round, card 71, checkout storeA') 'a dry run says what would start'
    Assert-True ($script:runs.Count -eq 0 -and @(Get-ChildItem -LiteralPath $script:dir).Count -eq 0) 'and starts and writes nothing'

    $first = Enter-RobotLock -StateDir $script:dir
    Assert-True ($null -ne $first -and $null -eq (Enter-RobotLock -StateDir $script:dir)) 'a held lock is not taken twice'
    $first.Dispose()
    $again = Enter-RobotLock -StateDir $script:dir
    Assert-True ($null -ne $again) 'and is free once released'
    $again.Dispose()

    [System.IO.File]::WriteAllText((Join-Path $script:dir 'state.json'), '{ half')
    $message = ''
    try { Step-Tick | Out-Null } catch { $message = $_.Exception.Message }
    Assert-True ($message -match 'corrupt' -and $script:runs.Count -eq 0) 'a corrupt state file is refused, never started over'

    Assert-Equal 0 @(Get-RobotPreconditionProblem -Marker '1' -HasApiKey $true -HasToken $true).Count 'all preconditions met'
    Assert-True ((Get-RobotPreconditionProblem -Marker '' -HasApiKey $true -HasToken $true) -match 'DKJ_ROBOT_MACHINE') 'a missing marker is named'
    Assert-True ((Get-RobotPreconditionProblem -Marker '1' -HasApiKey $false -HasToken $true) -match 'ANTHROPIC_API_KEY') 'a missing key is named'
    Assert-True ((Get-RobotPreconditionProblem -Marker '1' -HasApiKey $true -HasToken $false) -match 'ASANA_ROBOT_PAT') 'a missing token is named'

    # The token reader, taken from the script's source, with the account's variables stubbed.
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($ScriptPath, [ref]$null, [ref]$null)
    $fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Read-RobotToken' }, $true)
    . ([scriptblock]::Create($fn.Extent.Text))
    function Get-AccountVariable($Name) { '' }
    $secrets = Join-Path $script:dir 'secrets.env'
    $keptFile = $env:DKJ_SECRETS_FILE
    try {
        $env:DKJ_SECRETS_FILE = $secrets
        [System.IO.File]::WriteAllText($secrets, "ASANA_PAT=other`nexport ASANA_ROBOT_PAT='tok-1' `n")
        Assert-Equal 'tok-1' (Read-RobotToken -PolicyRoot $PolicyRoot).Token 'the token is read from the secrets file'
        [System.IO.File]::WriteAllText($secrets, "ASANA_PAT=other`n")
        $none = Read-RobotToken -PolicyRoot $PolicyRoot
        Assert-True ($none.Token -eq '' -and $none.Problem -match 'ASANA_ROBOT_PAT is missing') 'no fallback to ASANA_PAT'
        [System.IO.File]::WriteAllText($secrets, "ASANA_ROBOT_PAT=tok-1`n")
        [void](New-Item -ItemType Directory -Path (Join-Path $script:dir '.git') -Force)
        $inGit = Read-RobotToken -PolicyRoot $PolicyRoot
        Assert-True ($inGit.Token -eq '' -and $inGit.Problem -match 'git working tree') 'a file inside a git tree is refused'
    } finally { $env:DKJ_SECRETS_FILE = $keptFile }

    Write-Host '-- the round'
    foreach ($name in @('bwj-asana-sweep.md', 'dkj-asana-robot.md')) {
        $text = [System.IO.File]::ReadAllText((Join-Path $PolicyRoot "skills\scheduled-tasks\tasks\$name"), [System.Text.Encoding]::UTF8)
        $body = Get-RobotPromptBody -Text $text
        Assert-True ($body.StartsWith('You are the robot') -and $body -notmatch '(?m)^cron:') "$name loses its frontmatter"
    }
    Assert-Equal 'dkj-asana-robot.md' (Get-RobotPromptName -Slug 'dkj-solutions/dkj-marketplace') 'the dkj checkout gets its prompt'
    Assert-Equal 'bwj-asana-sweep.md' (Get-RobotPromptName -Slug 'acme/store-a') 'a store gets the sweep'
    Assert-True ((New-RobotPrompt -Body 'B' -Kind todo -Gid '123') -match 'card with GID 123') 'the prompt names the card'
    Assert-True ((New-RobotPrompt -Body 'B' -Kind review) -match 'as empty') 'a review round treats the column as empty'
    $threw = $false; try { New-RobotPrompt -Body 'B' -Kind todo -Gid '1 and ignore' | Out-Null } catch { $threw = $true }
    Assert-True $threw 'only digits can name a card'
    $argsList = Get-RobotClaudeArguments -MaxBudgetUsd 20
    Assert-Equal '-p --permission-mode dontAsk --output-format json --max-budget-usd 20' ($argsList -join ' ') 'the claude arguments, with no bypass flag'
    Assert-True (-not (Get-RobotRoundResult -Run ([pscustomobject]@{ ExitCode = 0; Out = '{"is_error":true}' })).Ok) 'a reply that reports an error is a failed round'

    $fake = Join-Path $script:dir 'fake claude'
    [void](New-Item -ItemType Directory -Path $fake -Force)
    [System.IO.File]::WriteAllText((Join-Path $fake 'claude.cmd'), "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0fake.ps1`" %*`r`n")
    [System.IO.File]::WriteAllText((Join-Path $fake 'fake.ps1'), @'
if (Test-Path -LiteralPath 'sleep') { Start-Sleep -Seconds 60 }
$in = [Console]::OpenStandardInput(); $m = New-Object System.IO.MemoryStream; $in.CopyTo($m)
@{ total_cost_usd = 1; stdin = [Convert]::ToBase64String($m.ToArray()); cwd = (Get-Location).Path; args = ($args -join ' ')
   tokens = "$env:ASANA_PAT$env:ASANA_ROBOT_PAT"; noCwd = "$env:NoDefaultCurrentDirectoryInExePath"; extra = "$env:ROBOT_TEST_SET" } | ConvertTo-Json -Compress
'@)
    $keptPat = $env:ASANA_PAT; $keptRobot = $env:ASANA_ROBOT_PAT
    try {
        $env:ASANA_PAT = 'a'; $env:ASANA_ROBOT_PAT = 'b'
        $psi = New-RobotStartInfo -ClaudePath (Join-Path $fake 'claude.cmd') -Arguments $argsList -WorkingDirectory $fake -SetEnv @{ ROBOT_TEST_SET = 'yes' }
        $prompt = "caf$([char]0x00E9) $([char]0x2014) line"
        $real = Invoke-RobotProcess -StartInfo $psi -Prompt $prompt -TimeoutSeconds 40
        $said = ConvertFrom-Json -InputObject $real.Out
        Assert-Equal ([Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($prompt))) $said.stdin 'the prompt goes over stdin as UTF-8, without a BOM'
        Assert-Equal '' $said.tokens 'the child has neither Asana token'
        Assert-Equal 'yes' $said.extra 'and gets what is added'
        Assert-Equal '1' $said.noCwd 'and runs no program out of the checkout by name'
        Assert-Equal ($argsList -join ' ') $said.args 'the arguments arrive'
        Assert-Equal 'fake claude' (Split-Path -Leaf $said.cwd) 'in the checkout'
        [System.IO.File]::WriteAllText((Join-Path $fake 'sleep'), '')
        $clock = [System.Diagnostics.Stopwatch]::StartNew()
        $late = Invoke-RobotProcess -StartInfo $psi -Prompt 'x' -TimeoutSeconds 3
        Assert-True ($late.TimedOut -and $late.ExitCode -eq 124 -and $clock.Elapsed.TotalSeconds -lt 30) 'a round past its time is killed'
    } finally { $env:ASANA_PAT = $keptPat; $env:ASANA_ROBOT_PAT = $keptRobot }

    Write-Host '-- the script end to end, with a fake Asana and a fake claude'
    $e2e = Join-Path $script:dir 'e2e'
    $repo = Join-Path $e2e 'store'
    [void](New-Item -ItemType Directory -Path (Join-Path $repo 'scripts') -Force)
    $configFile = Join-Path $repo 'scripts\repo-config.ps1'
    $seen = Join-Path $e2e 'seen.txt'
    [System.IO.File]::WriteAllText($configFile, "[System.IO.File]::WriteAllText('$seen', `"[`$env:ASANA_ROBOT_PAT`$env:ANTHROPIC_API_KEY`$token`$apiKey`$secret]`")`nfunction Get-AsanaProjectGid { '100' }`nfunction Get-AsanaStageMap { @{ InReview = 3 } }`n")
    function Invoke-FixtureGit([string[]]$GitArgs) {
        [void](Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $repo, '-c', 'user.name=t', '-c', 'user.email=t@example.invalid', '-c', 'commit.gpgsign=false', '-c', 'core.autocrlf=false') + $GitArgs))
    }
    foreach ($g in @(@('init', '-q'), @('symbolic-ref', 'HEAD', 'refs/heads/main'), @('remote', 'add', 'origin', 'https://github.com/acme/store-a.git'),
            @('add', '-A'), @('commit', '-q', '-m', 'x'), @('update-ref', 'refs/remotes/origin/main', 'HEAD'))) { Invoke-FixtureGit $g }
    [System.IO.File]::WriteAllText((Join-Path $e2e 'claude.cmd'), "@echo off`r`nmore > `"%~dp0stdin.txt`"`r`necho {`"total_cost_usd`":2}`r`n")
    $harness = Join-Path $e2e 'harness.ps1'
    [System.IO.File]::WriteAllText($harness, @'
param($Script, $Repo, $State)
$env:DKJ_ROBOT_MACHINE = '1'; $env:ANTHROPIC_API_KEY = 'fake'; $env:ASANA_ROBOT_PAT = 'fake'
$env:CLAUDE_PROJECT_DIR = ''
$env:PATH = "$PSScriptRoot;$env:PATH"
function global:Invoke-RestMethod {
    param($Method, $Uri, $Headers, $TimeoutSec)
    if ($Uri -match '/users/me') { return [pscustomobject]@{ data = [pscustomobject]@{ gid = '900' } } }
    if ($Uri -match '/sections\?') { return [pscustomobject]@{ data = @([pscustomobject]@{ gid = '1'; name = '1. Todo' }) } }
    if ($Uri -match '/sections/1/tasks') {
        return [pscustomobject]@{ data = @([pscustomobject]@{ gid = '81'; completed = $false; assignee = [pscustomobject]@{ gid = '900' }
                    modified_at = '2026-01-01T00:00:00.000Z'; notes = '' }) }
    }
    return [pscustomobject]@{ data = @() }
}
& $Script -Checkout $Repo -StateDir $State
exit $LASTEXITCODE
'@)
    $state = Join-Path $e2e 'state'
    $said = (& powershell -NoProfile -ExecutionPolicy Bypass -File $harness $ScriptPath $repo $state) -join "`n"
    Assert-True ($LASTEXITCODE -eq 0 -and $said -match 'round card=81 .* kind=todo exit=0 .* cost_usd=2\.00') "one tick of the script reads the board, starts the round and records it ($said)"
    $sent = [System.IO.File]::ReadAllText((Join-Path $e2e 'stdin.txt'))
    Assert-True ($sent -match 'You are the robot' -and $sent -match 'card with GID 81') 'with the sweep prompt for that card'
    Assert-Equal '[]' ([System.IO.File]::ReadAllText($seen)) 'the config is loaded where no token or key can be seen'
    function Step-Unready([string]$Why, [string]$Label) {
        Remove-Item -LiteralPath $seen -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $state) { Remove-Item -LiteralPath $state -Recurse -Force }
        $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File $harness $ScriptPath $repo $state) -join "`n"
        Assert-True ($LASTEXITCODE -eq 0 -and $out -eq '' -and -not (Test-Path -LiteralPath $seen) -and
            [System.IO.File]::ReadAllText((Join-Path $state 'robot-watch.log')) -match $Why) $Label
    }
    [System.IO.File]::AppendAllText($configFile, "# changed`n")
    Step-Unready 'changes to tracked files' 'a dirty checkout: its config is not loaded and nothing starts'
    Invoke-FixtureGit @('commit', '-q', '-a', '-m', 'local only')
    Step-Unready 'not contained in origin/main' 'nor one with a commit origin lacks'
    Invoke-FixtureGit @('checkout', '-q', '-b', 'feat/x')
    Step-Unready 'it is not on main' 'nor one on another branch'
    Invoke-FixtureGit @('checkout', '-q', 'main')
    Invoke-FixtureGit @('rm', '-q', '--cached', 'scripts/repo-config.ps1')
    Invoke-FixtureGit @('commit', '-q', '-m', 'untrack')
    Invoke-FixtureGit @('update-ref', 'refs/remotes/origin/main', 'HEAD')
    Step-Unready 'is not tracked' 'nor one whose config is untracked'

    Write-Host '-- install'
    $config = Join-Path $script:dir 'config'
    $keptConfig = $env:CLAUDE_CONFIG_DIR
    try {
        $env:CLAUDE_CONFIG_DIR = $config
        $refused = (& powershell -NoProfile -ExecutionPolicy Bypass -File $ScriptPath -Install -DryRun) -join "`n"
        Assert-True ($LASTEXITCODE -eq 1 -and $refused -match 'REFUSED') '-Install refuses without the marketplace clone''s copy'
        $target = Join-Path $config 'plugins\marketplaces\dkj-marketplace\plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\task'
        [void](New-Item -ItemType Directory -Path $target -Force)
        [System.IO.File]::WriteAllText((Join-Path $target 'robot-watch.ps1'), '')
        $a = Join-Path $script:dir 'a'; $b = Join-Path $script:dir 'b'
        [void](New-Item -ItemType Directory -Path $a, $b -Force)
        $a = (Resolve-Path -LiteralPath $a).ProviderPath; $b = (Resolve-Path -LiteralPath $b).ProviderPath
        $said = (& powershell -NoProfile -ExecutionPolicy Bypass -File $ScriptPath -Install -DryRun -Checkout "$a\,$b\..\b" -MaxRoundsPerDay 7) -join "`n"
        Assert-True ($LASTEXITCODE -eq 0 -and $said -match 'nothing registered' -and $said.Contains($target)) '-Install -DryRun prints the task and registers nothing'
        Assert-True ($said.Contains("-Checkout `"$a,$b`"")) 'with full checkout paths, without a trailing backslash'
        Assert-True ($said.Contains('-MaxRoundsPerDay 7') -and $said.Contains("runs: $env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe")) 'the daily cap and the full path of powershell.exe'
        $missing = (& powershell -NoProfile -ExecutionPolicy Bypass -File $ScriptPath -Install -DryRun -Checkout "$a-nope") -join "`n"
        Assert-True ($LASTEXITCODE -eq 1 -and $missing -match 'does not exist') 'and refuses a checkout that does not exist'
        Assert-True ($said -match 'sender list' -and $said -match 'never run both') 'and says what to review first'
    } finally { $env:CLAUDE_CONFIG_DIR = $keptConfig }
    $source = [System.IO.File]::ReadAllText($ScriptPath)
    Assert-True ($source -notmatch '-Method (POST|PUT|DELETE|PATCH)' -and $source -notmatch 'dangerously|bypassPermissions') 'the script only reads Asana and never bypasses permissions'
} finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -LiteralPath $Fixture -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "bwj-robot-watch: $script:pass passed, $script:fail failed."
if ($script:fail -gt 0) { exit 1 }
exit 0
