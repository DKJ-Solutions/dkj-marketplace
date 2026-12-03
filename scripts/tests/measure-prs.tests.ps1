<#
.SYNOPSIS
    Regression tests for scripts/lib/measure-prs-lib.ps1 -- the phase split behind measure-prs.ps1 (#4792).

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/measure-prs.tests.ps1

    IT DOES NOT CALL gh, AND THAT IS THE POINT OF THE LIB. The fixtures are the timestamps of real merged
    pull requests in this repo (2026-12-03), so the shapes pinned are the ones measured: a PR merged by a
    live ship, one merged by the sweep after its settle window, and one that paid two forward laps.

    THE ONE PROPERTY THIS FILE EXISTS TO HOLD: every minute goes to exactly one phase, so the phases sum
    to the total. The scratch prototype behind #4791 broke it -- it measured the first round from the
    commit date, so a PR's "first CI" came out longer than the PR itself.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
. (Join-Path $RepoRoot 'scripts\lib\measure-prs-lib.ps1')

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) {
        $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green
    } else {
        $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red
    }
}

function Assert-Near {
    param([double]$Expected, [double]$Actual, [string]$Name)
    if ([math]::Abs($Expected - $Actual) -lt 0.01) {
        $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green
    } else {
        $script:fail++; Write-Host "  [FAIL] $Name`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red
    }
}

function Get-PhaseSum($tl) {
    $s = 0.0
    foreach ($p in (Get-PrStopwatchPhaseNames)) { $s += $tl.$p }
    return $s
}

function New-Round($pushed, $done, [switch]$Lap) {
    return [pscustomobject]@{ Pushed = $pushed; Done = $done; IsLap = [bool]$Lap }
}

# ---------------------------------------------------------------------------------------------------
Write-Host 'Test-PrTrunkMergeMessage -- which head is a forward lap'
Assert-True (Test-PrTrunkMergeMessage "Merge branch 'main' into feat/4763-vault-move-script") 'git''s own merge message of the trunk is a lap'
Assert-True (Test-PrTrunkMergeMessage "Merge remote-tracking branch 'origin/main' into fix/x`n`nbody") 'a merge of the remote trunk is a lap, and only the first line is read'
Assert-True (-not (Test-PrTrunkMergeMessage "Merge branch 'feat/other' into feat/x")) 'a merge of a sibling branch is not a lap'
Assert-True (-not (Test-PrTrunkMergeMessage "feat: merge branch 'main' handling")) 'a subject that merely mentions merging is not a lap'
Assert-True (Test-PrTrunkMergeMessage "Merge branch 'develop' into feat/x" -Trunk 'develop') 'the trunk name comes from the caller'
Assert-True (-not (Test-PrTrunkMergeMessage '')) 'an empty message is not a lap'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTimeline -- a live ship merges within a minute of green (#4785)'
$live = Get-PrStopwatchTimeline -Created '2026-12-03T13:15:05Z' -Merged '2026-12-03T13:26:12Z' -Rounds @(
    New-Round '2026-12-03T13:15:10Z' '2026-12-03T13:25:40Z')
Assert-Near 11.117 $live.Total 'the total runs from open to merge'
Assert-Near 10.5 $live.CI 'the one round is CI'
Assert-Near 0.533 $live.GreenToMerge 'green to merge is the short tail'
Assert-Near $live.Total (Get-PhaseSum $live) 'the phases sum to the total'
Assert-True ($live.Laps -eq 0 -and $live.Rounds -eq 1) 'one round, no lap'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTimeline -- the sweep merges after its settle window (#4783)'
$swept = Get-PrStopwatchTimeline -Created '2026-12-03T13:10:09Z' -Merged '2026-12-03T13:33:37Z' -Rounds @(
    New-Round '2026-12-03T13:10:15Z' '2026-12-03T13:19:51Z')
Assert-Near 13.767 $swept.GreenToMerge 'the settle window shows as green to merge'
Assert-Near 0.1 $swept.Other 'the moments before the first push are Other'
Assert-Near $swept.Total (Get-PhaseSum $swept) 'the phases sum to the total'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTimeline -- two forward laps, the first superseded by the second (#4772)'
$lapped = Get-PrStopwatchTimeline -Created '2026-12-03T10:59:02Z' -Merged '2026-12-03T13:06:52Z' -Rounds @(
    (New-Round '2026-12-03T10:59:08Z' '2026-12-03T11:10:08Z'),
    (New-Round '2026-12-03T12:41:30Z' '2026-12-03T12:53:30Z' -Lap),
    (New-Round '2026-12-03T12:53:07Z' '2026-12-03T13:06:30Z' -Lap))
Assert-True ($lapped.Laps -eq 2) 'both lap heads count as laps'
Assert-Near 91.367 $lapped.WaitInLine 'the wait before the first lap is waiting in line'
Assert-Near 25.0 $lapped.ForwardLap 'overlapping laps are clamped, never counted twice'
Assert-Near $lapped.Total (Get-PhaseSum $lapped) 'the phases sum to the total'
$prev = $null; $ordered = $true
foreach ($s in $lapped.Segments) { if ($prev -and $s.Start -lt $prev.End) { $ordered = $false }; $prev = $s }
Assert-True $ordered 'the segments are in order and never overlap'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTimeline -- a trunk merge is a lap only after a green round'
$early = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T11:20:00Z' -Rounds @(
    New-Round '2026-12-03T11:00:00Z' '2026-12-03T11:10:00Z' -Lap)
Assert-True ($early.Laps -eq 0) 'the trunk merged in before the first push is no lap'
Assert-Near 60 $early.Other 'and the hour before that push is Other, not a wait in line'
Assert-Near 10 $early.CI 'its round is CI'
$afterRed = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T10:40:00Z' -Rounds @(
    [pscustomobject]@{ Pushed = '2026-12-03T10:00:00Z'; Done = '2026-12-03T10:10:00Z'; IsLap = $false; Conclusion = 'failure' },
    (New-Round '2026-12-03T10:15:00Z' '2026-12-03T10:25:00Z' -Lap))
Assert-True ($afterRed.Laps -eq 0) 'a trunk merge after a red round, to settle a conflict, is no lap'
Assert-Near 20 $afterRed.CI 'both rounds are CI'
Assert-Near 0 $afterRed.WaitInLine 'and nothing is a wait in line'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTimeline -- edges'
$none = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T10:30:00Z' -Rounds @()
Assert-Near 30 $none.Other 'no CI round at all: the whole PR is Other, not green to merge'
Assert-Near 0 $none.GreenToMerge 'and nothing is claimed as green to merge'
$partial = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T10:30:00Z' -Rounds @(
    [pscustomobject]@{ Pushed = '2026-12-03T10:01:00Z'; Done = $null; IsLap = $false },
    (New-Round '2026-12-03T10:02:00Z' '2026-12-03T10:12:00Z'))
Assert-True ($partial.Rounds -eq 1) 'a round without a completion is ignored'
$late = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T10:10:00Z' -Rounds @(
    New-Round '2026-12-03T10:01:00Z' '2026-12-03T10:20:00Z')
Assert-Near 9 $late.CI 'a round that completes after the merge is clamped to it'
Assert-Near $late.Total (Get-PhaseSum $late) 'and the phases still sum to the total'
$threw = $false
try { $null = Get-PrStopwatchTimeline -Created '2026-12-03T10:00:00Z' -Merged '2026-12-03T09:00:00Z' } catch { $threw = $true }
Assert-True $threw 'a merge before the open is refused, never reported as a negative total'

# ---------------------------------------------------------------------------------------------------
Write-Host 'Get-PrStopwatchTotals'
$totals = @(Get-PrStopwatchTotals -Timelines @($live, $swept, $lapped))
Assert-True ($totals.Count -eq 5) 'one row per phase'
$shareSum = 0.0; foreach ($r in $totals) { $shareSum += $r.Share }
Assert-Near 1 $shareSum 'the shares add up to the whole'
Assert-Near ($live.CI + $swept.CI + $lapped.CI) (@($totals | Where-Object { $_.Phase -eq 'CI' })[0].Minutes) 'a phase total is the sum over the PRs'
$empty = @(Get-PrStopwatchTotals -Timelines @())
Assert-True ($empty.Count -eq 5 -and @($empty | Where-Object { $_.Share -ne 0 }).Count -eq 0) 'no timelines: every share is zero, not a division by zero'

# ---------------------------------------------------------------------------------------------------
Write-Host ''
Write-Host "Result: $($script:pass) pass, $($script:fail) fail." -ForegroundColor $(if ($script:fail -gt 0) { 'Red' } else { 'Green' })
if ($script:fail -gt 0) { exit 1 }
exit 0
