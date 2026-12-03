<#
.SYNOPSIS
    Issue #4789's batch builder: merge every eligible armed pull request onto the trunk tip as one
    merge-batch/<run> branch and push it, so ci.yml certifies them all in one run. Run by
    merge-on-green.yml's batch job, from the trusted trunk, against a full checkout of 'main'.

.DESCRIPTION
    WHAT THE BATCH IS FOR, AND WHAT CERTIFIES IT: merge-batch-lib.ps1's header. This script only builds
    one, and it decides three things first:

      1. A batch is pointless below two members, and pointless when the picked pull request (member 1,
         the one this sweep ships first) is already covered by a batch that is green or still running --
         ship-pr will use or wait for that one.
      2. A head that was in a RED batch is not batched again until it moves (the red fallback), and if
         the picked one was, nothing is built: it will lap, and every batch built without it would be
         voided by that lap's merge.
      3. A member that does not merge cleanly onto the chain is left out; if member 1 does not, nothing
         is built, for the reason in 2.

    IT RUNS NO CODE FROM ANY PULL REQUEST. git merge reads the heads as data; a merge driver or filter
    named in a .gitattributes needs a git config entry this checkout does not have. The scripts run here
    come from 'trusted-main', as ship-pr's do.

    THE PUSH NEEDS THE PAT, AND THE WORKFLOW SUPPLIES IT the way the ship step does: an environment-only
    extraheader, never written to a .git/config. A push made with the job token starts no workflow run,
    and the whole point of the push is the CI run it starts.

    BATCHES ARE SWEPT HERE TOO: a merge-batch/* branch older than Get-MergeBatchMaxAgeHours is deleted.
    A spent batch costs nothing while it stands -- no certificate reads it once the trunk has moved past
    it -- so age is enough of a rule, and it cannot delete one a running ship is waiting on.

    FAIL-QUIET, NOT FAIL-CLOSED: nothing here can merge anything. Every early exit builds no batch, and a
    sweep with no batch ships exactly as it did before #4789.

.PARAMETER Candidates
    The picker's 'number:sha,...' list (ConvertTo-MergeBatchCandidateText), member 1 first.

.PARAMETER RunId
    Names the branch: merge-batch/<RunId>. Defaults to GITHUB_RUN_ID plus the attempt.

.PARAMETER NoPush
    Build the chain and report it, but push and delete nothing. For a local look.
#>
[CmdletBinding()]
param(
    [string]$Candidates = $env:BATCH_CANDIDATES,
    [string]$RunId = '',
    [switch]$NoPush
)

$ErrorActionPreference = 'Stop'

function Write-BatchOutcome {
    param([string]$Outcome, [string]$Reason, [string]$Tip = '')
    Write-Host "merge-batch: $Outcome -- $Reason"
    if ($env:GITHUB_OUTPUT) {
        [System.IO.File]::AppendAllText($env:GITHUB_OUTPUT, "outcome=$Outcome`ntip=$Tip`n", (New-Object System.Text.UTF8Encoding $false))
    }
}

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
$RepoRoot = Resolve-RepoRootOrFail -ScriptName 'build-merge-batch.ps1'
Set-Location $RepoRoot

. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\seam-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\entry-scaffold-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\merge-on-green-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\merge-batch-lib.ps1')
# THE TRUSTED TREE'S repo-config, not the checkout's: this script runs out of 'trusted-main'.
$configPath = Join-Path $PSScriptRoot '..\repo-config.ps1'
if (Test-Path -LiteralPath $configPath) { . $configPath }

if (-not $RunId) {
    $RunId = if ($env:GITHUB_RUN_ID) { "$($env:GITHUB_RUN_ID)-$(if ($env:GITHUB_RUN_ATTEMPT) { $env:GITHUB_RUN_ATTEMPT } else { '1' })" } else { "local-$PID" }
}
if ($RunId -notmatch '\A[A-Za-z0-9-]{1,40}\z') { Write-BatchOutcome -Outcome 'none' -Reason 'the run id is not a plain name'; exit 0 }

$members = @(ConvertFrom-MergeBatchCandidateText -Text $Candidates)
if ($members.Count -lt 2) { Write-BatchOutcome -Outcome 'none' -Reason 'fewer than two eligible pull requests'; exit 0 }

$repo = Get-SeamValue -Name 'Get-RepoName' -Default $env:GITHUB_REPOSITORY
$checkName = Get-SeamValue -Name 'Get-CiTestCheckName' -Default ''
if (-not $repo -or -not $checkName) { Write-BatchOutcome -Outcome 'none' -Reason 'the repo or its test check name is not configured (Get-RepoName, Get-CiTestCheckName)'; exit 0 }

$fetch = Invoke-NativeCapture -FilePath 'git' -Arguments @('fetch', '--quiet', 'origin', 'main')
if ($fetch.ExitCode -ne 0) { Write-BatchOutcome -Outcome 'none' -Reason "'git fetch origin main' failed"; exit 0 }

# EVERY MEMBER'S HEAD, BY ITS PULL REF, AND STILL THE HEAD THE PICKER JUDGED. One pushed since the pick is
# left out: the picker has not judged its new head, so neither may the batch.
$present = @()
foreach ($m in $members) {
    $f = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('fetch', '--quiet', '--no-tags', 'origin', "refs/pull/$($m.Number)/head")
    $r = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('rev-parse', 'FETCH_HEAD')
    $now = "$(@($r.Output | Where-Object { $_ -and "$_".Trim() }) | Select-Object -First 1)".Trim()
    if ($f.ExitCode -eq 0 -and $now -ceq $m.Sha) { $present += $m } else { Write-Host "  #$($m.Number): its head moved since the pick, or could not be fetched -- left out" }
}
if ($present.Count -lt 2 -or $present[0].Number -ne $members[0].Number) {
    Write-BatchOutcome -Outcome 'none' -Reason 'the picked pull request or too many members could not be read at the judged head'; exit 0
}

# THE BATCHES ALREADY STANDING: swept by age, read for red members, and asked whether one covers member 1.
$tips = @(Get-MergeBatchTips -Remote 'origin')
$live = @()
$maxAge = (Get-MergeBatchMaxAgeHours) * 3600
$nowEpoch = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
foreach ($tip in $tips) {
    $chain = @(Get-MergeBatchChain -Tip $tip -Remote 'origin')
    $ct = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('log', '-1', '--format=%ct', $tip.Sha)
    $epoch = 0L
    [void][long]::TryParse("$(@($ct.Output) | Select-Object -First 1)".Trim(), [ref]$epoch)
    if ($epoch -gt 0 -and ($nowEpoch - $epoch) -gt $maxAge) {
        if ($NoPush) { Write-Host "  $($tip.Ref): older than $(Get-MergeBatchMaxAgeHours)h -- would be deleted" }
        else {
            $del = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('push', '--quiet', 'origin', '--delete', $tip.Ref)
            Write-Host "  $($tip.Ref): older than $(Get-MergeBatchMaxAgeHours)h -- $(if ($del.ExitCode -eq 0) { 'deleted' } else { 'could not be deleted' })"
        }
        continue
    }
    $state = Get-MergeBatchCheckStateFor -Repo $repo -Sha $tip.Sha -RequiredNames @($checkName)
    $live += [pscustomobject]@{ Tip = $tip; Chain = $chain; State = $state }
}

$redHeads = @($live | Where-Object { $_.State -eq 'red' } | ForEach-Object { @($_.Chain | ForEach-Object { $_.Head }) })
if ($redHeads -contains $present[0].Sha) {
    Write-BatchOutcome -Outcome 'none' -Reason "PR #$($present[0].Number) was in a batch that went red at this head -- it laps on its own (the red fallback)"; exit 0
}
$usable = @($live | Where-Object { $_.State -ne 'red' } | ForEach-Object { $_.Tip })
if ($usable.Count -gt 0) {
    $cover = Get-MergeBatchCover -HeadSha $present[0].Sha -MainRef 'origin/main' -RepoRoot $RepoRoot -Tips $usable
    if ($cover.Covered) {
        Write-BatchOutcome -Outcome 'covered' -Reason "PR #$($present[0].Number) is already member $($cover.Position) of $($cover.Ref) -- ship-pr uses or waits for that batch" -Tip $cover.Tip; exit 0
    }
}

$chosen = @($present | Where-Object { $redHeads -notcontains $_.Sha })
if ($chosen.Count -lt 2) { Write-BatchOutcome -Outcome 'none' -Reason 'fewer than two members left once heads from a red batch are set aside'; exit 0 }

# THE CHAIN: one two-parent commit per member, on the trunk tip, in the picker's order.
$co = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('checkout', '--quiet', '--detach', 'origin/main')
if ($co.ExitCode -ne 0) { Write-BatchOutcome -Outcome 'none' -Reason 'could not check out origin/main'; exit 0 }
$ident = @('-c', 'user.name=merge-on-green', '-c', 'user.email=merge-on-green@users.noreply.github.com', '-c', 'commit.gpgsign=false')
$merged = @()
foreach ($m in $chosen) {
    $subject = "$(Get-MergeBatchSubjectPrefix)#$($m.Number)"
    $mg = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments (@($ident) + @('merge', '--quiet', '--no-ff', '--no-edit', '-m', $subject, $m.Sha))
    if ($mg.ExitCode -ne 0) {
        [void](Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('merge', '--abort'))
        if ($merged.Count -eq 0) { Write-BatchOutcome -Outcome 'none' -Reason "PR #$($m.Number) does not merge cleanly onto the trunk -- nothing to batch behind it"; exit 0 }
        Write-Host "  #$($m.Number): does not merge cleanly onto the batch -- left out"
        continue
    }
    $merged += $m
}
if ($merged.Count -lt 2) { Write-BatchOutcome -Outcome 'none' -Reason 'fewer than two members merged cleanly'; exit 0 }

$tipRead = Invoke-NativeCapture -FilePath 'git' -DiscardStderr -Arguments @('rev-parse', 'HEAD')
$newTip = "$(@($tipRead.Output) | Select-Object -First 1)".Trim()
$ref = "refs/heads/$(Get-MergeBatchBranchPrefix)$RunId"
$list = (@($merged | ForEach-Object { "#$($_.Number)" }) -join ', ')
if ($NoPush) { Write-BatchOutcome -Outcome 'built' -Reason "$list on $newTip (not pushed: -NoPush)" -Tip $newTip; exit 0 }
$push = Invoke-NativeCapture -FilePath 'git' -Arguments @('push', '--quiet', 'origin', "HEAD:$ref")
if ($push.ExitCode -ne 0) {
    @($push.Output) | Where-Object { $_ -and "$_".Trim() } | Select-Object -Last 3 | ForEach-Object { Write-Host "  $_" }
    Write-BatchOutcome -Outcome 'none' -Reason "the batch could not be pushed to $ref"; exit 0
}
Write-BatchOutcome -Outcome 'built' -Reason "$list pushed to $ref -- CI certifies them in one run" -Tip $newTip
exit 0
