<#
.SYNOPSIS
    Issue #5040's batch sweep: delete every merge-batch/* branch on the remote that is older than
    Get-MergeBatchMaxAgeHours. Run by merge-on-green.yml's sweep-batches job, from the trusted trunk, on
    EVERY run of that workflow.

.DESCRIPTION
    WHY IT IS ITS OWN SCRIPT. The age rule used to live inside build-merge-batch.ps1, which runs only when
    the picker hands over a batch to build. With nothing to build, nothing swept, and spent batches stood on
    the remote for days (measured December 11, 2026: two of them, two days old). The rule is defined once now,
    in merge-batch-lib.ps1 (Test-MergeBatchExpired); the builder only skips a spent tip as not live, and this
    script is the one that deletes it.

    A SPENT BATCH COSTS NOTHING WHILE IT STANDS -- no certificate reads it once the trunk has moved past it --
    so age is enough of a rule, and it cannot delete a batch a running ship is waiting on: that one is minutes
    old, and the bound is hours. A tip whose commit date cannot be read is left standing, never deleted on a
    guess.

    THE DELETE NEEDS THE PAT for the same reason the builder's push does: it is a write to the remote, held
    exactly as there. BATCH_PUSH_TOKEN is read once, removed from this process's environment, and laid on as
    an environment-only extraheader for the delete alone (Invoke-PushWithToken). Every fetch runs without it.

    FAIL-QUIET: nothing here can merge or ship anything, and a batch that could not be deleted is retried by
    the next run. A failed delete is reported and the script still exits 0, so housekeeping never reddens the
    workflow.

.PARAMETER NoPush
    Report what would be deleted and delete nothing. For a local look.
#>
[CmdletBinding()]
param(
    [switch]$NoPush
)

$ErrorActionPreference = 'Stop'

# THE PAT IS HELD FOR THE DELETE ALONE, as in the builder (Sebastian #23).
$script:PushToken = "$env:BATCH_PUSH_TOKEN"
Remove-Item -Path 'env:BATCH_PUSH_TOKEN' -ErrorAction SilentlyContinue

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
$RepoRoot = Resolve-RepoRootOrFail -ScriptName 'sweep-merge-batches.ps1'
Set-Location $RepoRoot

. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\merge-batch-lib.ps1')

try {
    $tips = @(Get-MergeBatchTips -Remote 'origin')
    $nowEpoch = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $maxHours = Get-MergeBatchMaxAgeHours
    $expired = 0
    $deleted = 0
    foreach ($tip in $tips) {
        $epoch = Get-MergeBatchTipEpoch -Tip $tip -Remote 'origin'
        if (-not (Test-MergeBatchExpired -CommitEpoch $epoch -NowEpoch $nowEpoch -MaxAgeHours $maxHours)) { continue }
        $expired++
        if ($NoPush) { Write-Host "  $($tip.Ref): older than $($maxHours)h -- would be deleted"; continue }
        $del = Invoke-PushWithToken -Token $script:PushToken -Arguments @('push', '--quiet', 'origin', '--delete', $tip.Ref)
        if ($del.ExitCode -eq 0) { $deleted++ }
        else { @($del.Output) | Where-Object { $_ -and "$_".Trim() } | Select-Object -Last 2 | ForEach-Object { Write-Host "    $_" } }
        Write-Host "  $($tip.Ref): older than $($maxHours)h -- $(if ($del.ExitCode -eq 0) { 'deleted' } else { 'could not be deleted' })"
    }
    Write-Host "sweep-merge-batches: $($tips.Count) batch branch(es) standing, $expired spent, $(if ($NoPush) { 'none deleted (-NoPush)' } else { "$deleted deleted" })"
} catch {
    Write-Host "sweep-merge-batches: the sweep stopped -- $(Format-SafeProseToken -Value $_.Exception.Message); the next run tries again"
}
exit 0
