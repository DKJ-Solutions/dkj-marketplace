<#
.SYNOPSIS
    Tests for the -NoResolves rule's core half (#5350): scripts/lib/no-resolves-hold-lib.ps1 (the branch
    number, the bwj-enabled test, the extension-lib search, the orchestration, the receipt reason), the
    extension's Get-NoResolvesMergeHold with its issue read stubbed, and the wiring in ship-pr.ps1.

.DESCRIPTION
    No gh and no network: the extension predicate's one read (Read-AsanaIssueBlockState) is replaced by a
    function defined after the dot-source, and the orchestration is driven through -LibDir against a
    throwaway extension lib that answers canned verdicts. The hook as a process is covered by
    guard-stale-paste-block.tests.ps1, which must stay green beside this suite.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$ExtLib   = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\lib'

. (Join-Path $RepoRoot 'scripts\lib\no-resolves-hold-lib.ps1')
. (Join-Path $ExtLib 'asana-task-lib.ps1')

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    param($Expected, $Actual, [string]$Name)
    if ($Expected -eq $Actual) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

$work = Join-Path ([System.IO.Path]::GetTempPath()) ("nrh-" + [guid]::NewGuid().ToString('n'))
New-Item -ItemType Directory -Path $work | Out-Null
try {
    # --- the branch number -----------------------------------------------------------------------
    Write-Host 'the branch number' -ForegroundColor Cyan
    Assert-Equal 5350 (Get-BranchIssueNumber -Branch 'fix/5350-noresolves-golive-check') 'prefix/<n>-name names its issue'
    Assert-Equal 0 (Get-BranchIssueNumber -Branch 'fix/no-number-here') 'a branch with no number names none'
    Assert-Equal 0 (Get-BranchIssueNumber -Branch 'main') 'the trunk names none'
    Assert-Equal 0 (Get-BranchIssueNumber -Branch '') 'an empty name names none'
    Assert-Equal 0 (Get-BranchIssueNumber -Branch 'fix/12345678901-too-long') 'more than nine digits is not an issue number'

    # --- bwj enabled -----------------------------------------------------------------------------
    Write-Host 'the bwj-enabled test' -ForegroundColor Cyan
    function New-Repo([string]$Settings) {
        $r = Join-Path $work ([guid]::NewGuid().ToString('n'))
        New-Item -ItemType Directory -Path (Join-Path $r '.claude') -Force | Out-Null
        if ($null -ne $Settings) { [System.IO.File]::WriteAllText((Join-Path $r '.claude\settings.json'), $Settings) }
        return $r
    }
    Assert-True (Test-BwjExtensionEnabled -RepoRoot (New-Repo '{"enabledPlugins":{"dkj-repo-workflow@dkj-marketplace":true,"dkj-repo-workflow-bwj@dkj-marketplace":true}}')) 'enabled: true'
    Assert-True (-not (Test-BwjExtensionEnabled -RepoRoot (New-Repo '{"enabledPlugins":{"dkj-repo-workflow-bwj@dkj-marketplace":false}}'))) 'present but false: not enabled'
    Assert-True (-not (Test-BwjExtensionEnabled -RepoRoot (New-Repo '{"enabledPlugins":{"dkj-repo-workflow@dkj-marketplace":true}}'))) 'another plugin only: not enabled'
    Assert-True (-not (Test-BwjExtensionEnabled -RepoRoot (New-Repo '{"permissions":{}}'))) 'no enabledPlugins: not enabled'
    Assert-True (-not (Test-BwjExtensionEnabled -RepoRoot (New-Repo $null))) 'missing settings file: not enabled'
    Assert-True (-not (Test-BwjExtensionEnabled -RepoRoot (New-Repo '{ not json'))) 'unparseable settings: not enabled'

    # --- the extension lib search ----------------------------------------------------------------
    Write-Host 'the extension lib search' -ForegroundColor Cyan
    $payload = Join-Path $work 'payload'
    $payloadRel = Join-Path $payload 'scripts\release'
    $payloadLib = Join-Path $payload 'extensions\dkj-repo-workflow-bwj\scripts\lib'
    New-Item -ItemType Directory -Path $payloadRel, $payloadLib -Force | Out-Null
    Assert-True ($null -eq (Find-BwjExtensionLibDir -ReleaseDir $payloadRel)) 'the folder exists but holds no lib: none'
    Set-Content -LiteralPath (Join-Path $payloadLib 'asana-task-lib.ps1') -Value '# stub' -Encoding Ascii
    Assert-Equal (Join-Path $payloadRel '..\..\extensions\dkj-repo-workflow-bwj\scripts\lib') (Find-BwjExtensionLibDir -ReleaseDir $payloadRel) 'plugin payload layout'
    $srcRoot = Join-Path $work 'src'
    $srcRel = Join-Path $srcRoot 'scripts\release'
    $srcLib = Join-Path $srcRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\lib'
    New-Item -ItemType Directory -Path $srcRel, $srcLib -Force | Out-Null
    Set-Content -LiteralPath (Join-Path $srcLib 'asana-task-lib.ps1') -Value '# stub' -Encoding Ascii
    Assert-Equal (Join-Path $srcRel '..\..\plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\lib') (Find-BwjExtensionLibDir -ReleaseDir $srcRel) "the source repo's root mirror layout"
    Assert-True ($null -eq (Find-BwjExtensionLibDir -ReleaseDir (Join-Path $work 'nowhere\scripts\release'))) 'neither layout: none'
    Assert-True ($null -ne (Find-BwjExtensionLibDir -ReleaseDir (Join-Path $RepoRoot 'scripts\release'))) 'the live tree: the root mirror finds this repo''s extension'
    Assert-True ($null -ne (Find-BwjExtensionLibDir -ReleaseDir (Join-Path $RepoRoot 'plugins\dkj-repo-workflow\scripts\release'))) 'the live tree: the plugin payload finds it too'

    # --- the predicate, its read stubbed ---------------------------------------------------------
    Write-Host 'Get-NoResolvesMergeHold (read stubbed)' -ForegroundColor Cyan
    $taskBody = "Work.`n<!-- asana-task: 1234 -->"
    $block = "<!-- asana-paste-block -->`nFraming.`n---`nGitHub issue o/r#7 is now closed.`n`nTE BEKIJKEN OP`nhttps://x.invalid/r`n---"
    function New-St([string]$State = 'OPEN', [string]$Body = $taskBody, $Comments = @(), $Reopen = $null, [bool]$Ok = $true, [bool]$Truncated = $false) {
        [pscustomobject]@{ Ok = $Ok; State = $State; Labels = @(); Body = $Body; Comments = @($Comments); LastReopenedAt = $Reopen; Truncated = $Truncated; Error = '' }
    }
    function c([string]$b, [string]$at) { [pscustomobject]@{ Body = $b; CreatedAt = $at } }
    function Read-AsanaIssueBlockState { param($Owner, $Repo, $Number, $TimeoutMs, $WorkingDirectory) return $script:stub }
    function Hold { Get-NoResolvesMergeHold -Owner 'DKJ-Solutions' -Repo 'xoxo' -Number 7 -TimeoutMs 20000 }

    $script:stub = New-St -Comments @(c 'just a comment' '2026-10-01T10:00:00Z')
    $h = Hold
    Assert-Equal 'hold' $h.Verdict 'open, one task, no block: hold'
    Assert-True ($h.Headline -match '\ADKJ-Solutions/xoxo#7 links an Asana task and carries no go-live block, so this -NoResolves merge would leave it open') 'the headline names the issue and the reason'
    Assert-True ((@($h.Fix) -join "`n") -match 'build-golive-block\.ps1 -Issue 7 .*-Post' -and (@($h.Fix) -join "`n") -match 'open-pr\.ps1 -NoResolves' -and (@($h.Fix) -join "`n") -match 'with -NoMerge') 'the fix lines: open with -NoMerge / open-pr, post the block, ship again'
    $script:stub = New-St -Reopen '2026-10-02T10:00:00Z' -Comments @(c $block '2026-10-01T10:00:00Z')
    $h = Hold
    Assert-True ($h.Verdict -eq 'hold' -and $h.Headline -match 'only a go-live block from before its last reopen') 'a block from before the last reopen: hold, saying so'
    $script:stub = New-St -Comments @(c $block '2026-10-01T10:00:00Z')
    Assert-Equal 'pass' (Hold).Verdict 'a block for this round: pass'
    $script:stub = New-St -Body 'No task here.'
    Assert-Equal 'pass' (Hold).Verdict 'no Asana task linked: pass'
    $script:stub = New-St -Body "a https://app.asana.com/0/9/1 b https://app.asana.com/0/9/2"
    Assert-Equal 'pass' (Hold).Verdict 'two tasks linked: pass (the closed message posts nothing)'
    $script:stub = New-St -State 'CLOSED'
    Assert-Equal 'pass' (Hold).Verdict 'already closed: pass'
    $script:stub = New-St -Ok $false
    $h = Hold
    Assert-True ($h.Verdict -eq 'unknown' -and $h.Warning -match 'could not read #7, the issue this branch is cut for -- its go-live block was NOT checked') 'an unreadable issue: unknown, with the warning'
    $script:stub = New-St -Truncated $true
    $h = Hold
    Assert-True ($h.Verdict -eq 'unknown' -and $h.Warning -match 'could not judge the go-live block of #7') 'no block among truncated comments: unknown'
    $script:stub = New-St
    Assert-Equal 'unknown' (Get-NoResolvesMergeHold -Owner 'a' -Repo 'b' -Number 7 -TimeoutMs 500).Verdict 'no time left: unknown, no read attempted'
    Remove-Item function:Read-AsanaIssueBlockState

    # --- the orchestration, through a throwaway extension lib -----------------------------------
    Write-Host 'Invoke-NoResolvesMergeHoldCheck' -ForegroundColor Cyan
    $fakeLib = Join-Path $work 'fakelib'
    New-Item -ItemType Directory -Path $fakeLib | Out-Null
    function Set-FakeLib([string]$Body) { Set-Content -LiteralPath (Join-Path $fakeLib 'asana-task-lib.ps1') -Value $Body -Encoding Ascii }
    $bwjRepo = New-Repo '{"enabledPlugins":{"dkj-repo-workflow-bwj@dkj-marketplace":true}}'
    $plainRepo = New-Repo '{"enabledPlugins":{"dkj-repo-workflow@dkj-marketplace":true}}'
    $args0 = @{ ReleaseDir = $payloadRel; Branch = 'fix/7-thing'; RepoName = 'DKJ-Solutions/xoxo'; LibDir = $fakeLib }

    Set-FakeLib 'function Get-NoResolvesMergeHold { param($Owner,$Repo,$Number,$TimeoutMs,$WorkingDirectory) [pscustomobject]@{ Verdict = ''hold''; Headline = "$Owner/$Repo#$Number held"; Fix = @(''fix one'', ''fix two''); Warning = '''' } }'
    $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo @args0
    Assert-True ($r.Verdict -eq 'hold' -and $r.Headline -eq 'DKJ-Solutions/xoxo#7 held' -and @($r.Fix).Count -eq 2) 'bwj enabled: the predicate''s hold comes back with its lines, owner/repo/number passed'
    $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $plainRepo @args0
    Assert-Equal 'skip' $r.Verdict 'not bwj: skip, the lib is never loaded (the fake would have held)'
    $a1 = $args0.Clone(); $a1.Branch = "main"; $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo @a1
    Assert-Equal 'skip' $r.Verdict 'a branch cut for no issue: skip'
    $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo -ReleaseDir (Join-Path $work 'nowhere\scripts\release') -Branch 'fix/7-thing' -RepoName 'DKJ-Solutions/xoxo'
    Assert-True ($r.Verdict -eq 'unknown' -and $r.Warning -match 'was not found beside this script' -and $r.Warning -match 'was NOT checked') 'bwj enabled but the lib not found: unknown (fail open), saying not checked'
    $a2 = $args0.Clone(); $a2.RepoName = "not-a-pair"; $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo @a2
    Assert-Equal 'unknown' $r.Verdict 'an unresolvable repo name: unknown'
    Set-FakeLib 'throw "boom"'
    $r = Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo @args0
    Assert-True ($r.Verdict -eq 'unknown' -and $r.Warning -match 'failed to load or run') 'a lib that throws on load: unknown (fail open)'
    Set-FakeLib 'function Get-NoResolvesMergeHold { param($Owner,$Repo,$Number,$TimeoutMs,$WorkingDirectory) [pscustomobject]@{ Verdict = ''pass''; Headline = ''''; Fix = @(); Warning = '''' } }'
    Assert-Equal 'pass' (Invoke-NoResolvesMergeHoldCheck -RepoRoot $bwjRepo @args0).Verdict 'a pass comes back as pass'

    # --- the receipt reason ----------------------------------------------------------------------
    Write-Host 'the receipt reason' -ForegroundColor Cyan
    Assert-Equal "#5350 is still open: this -NoResolves merge closed no issue" (Get-NoResolvesReceiptHold -BranchNumber 5350 -State 'OPEN') 'open, no extension: says so'
    Assert-Equal "#5350 is still open: this -NoResolves merge closed no issue; the asana-closed-message workflow closes it once its go-live block is there" (Get-NoResolvesReceiptHold -BranchNumber 5350 -State 'OPEN' -Bwj) 'open with bwj: names the workflow'
    Assert-Equal '' (Get-NoResolvesReceiptHold -BranchNumber 5350 -State 'CLOSED' -Bwj) 'closed: nothing owed'
    Assert-Equal '' (Get-NoResolvesReceiptHold -BranchNumber 0 -State 'OPEN') 'no branch issue: nothing to say'
    Assert-True ((Get-NoResolvesReceiptHold -BranchNumber 5350 -State '') -match 'could not be read') 'unreadable state: says it could not be read, never clearance'
    . (Join-Path $RepoRoot 'scripts\lib\closeout-lib.ps1')
    Assert-Equal 'Do not clear: #5350 is still open: this -NoResolves merge closed no issue.' (Get-CloseOutVerdict -HoldReason (Get-NoResolvesReceiptHold -BranchNumber 5350 -State 'OPEN')) 'it prints as the Do not clear verdict'

    # --- the wiring and the mirrors --------------------------------------------------------------
    Write-Host 'the wiring' -ForegroundColor Cyan
    $ship = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'scripts\release\ship-pr.ps1'))
    Assert-True ($ship -match "no-resolves-hold-lib\.ps1") 'ship-pr loads the lib'
    Assert-True ($ship -match 'if \(\$NoResolves -and -not \$NoMerge -and \(Test-FunctionDefined ''Invoke-NoResolvesMergeHoldCheck''\)\)') 'the hold runs for -NoResolves without -NoMerge'
    Assert-True ($ship.IndexOf('Step 0e: the -NoResolves hold') -lt $ship.IndexOf('# --- Step 1: open the PR')) 'and before step 1 opens anything'
    Assert-True ($ship -match '-Outcome merged -Resolves \$Resolves\) -HoldReason \$noResolvesReceiptHold') 'the merged receipt carries the hold reason'
    foreach ($pair in @(@('scripts\release\ship-pr.ps1', 'plugins\dkj-repo-workflow\scripts\release\ship-pr.ps1'), @('scripts\lib\no-resolves-hold-lib.ps1', 'plugins\dkj-repo-workflow\scripts\lib\no-resolves-hold-lib.ps1'))) {
        Assert-True ([System.IO.File]::ReadAllText((Join-Path $RepoRoot $pair[0])) -ceq [System.IO.File]::ReadAllText((Join-Path $RepoRoot $pair[1]))) "mirror identical: $($pair[0])"
    }
    $hook = [System.IO.File]::ReadAllText((Join-Path $RepoRoot 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\hooks\guard-stale-paste-block.ps1'))
    Assert-True ($hook -match 'Get-NoResolvesMergeHold' -and $hook -notmatch '\$bVerdict') 'the hook asks the shared predicate, not a copy of it'
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ''
Write-Host "Passed: $script:pass  Failed: $script:fail"
if ($script:fail -gt 0) { exit 1 }
exit 0
