<#
.SYNOPSIS
    The one resolution of "where does this branch leave the trunk" (issue #5121): the merge-base of HEAD
    with origin/<trunk>, falling back to the local trunk.

.DESCRIPTION
    Two libs wrote this rule twice: gate-lib.ps1 (Get-GateChangedPaths, the affected-suite selection)
    and secret-scan-lib.ps1 (Get-SecretScanBase, the secret scan's range). Two copies of one rule drift,
    so both call Resolve-TrunkMergeBase now.

    THE RULE. The trunk is Get-TrunkBranchName's answer where the repo defines that seam, else 'main'.
    The candidates are 'origin/<trunk>' and then '<trunk>'; the FIRST that names a commit is the base,
    and only that one is tried for a merge-base. A local trunk is never a fallback for an origin/<trunk>
    that exists but shares no history with HEAD: that is an answer ("no merge-base"), not a missing ref.
    origin/<trunk> comes first because a local trunk behind its remote reports commits as the branch's
    own that have already landed.

    A LEAF, ON PURPOSE. The secret-scan lib deliberately did not load all of gate-lib for these ~20
    lines, so this file loads only command-probe-lib.ps1 (Test-FunctionDefined, for the optional seam),
    guarded, and does its own git reads: under the EAP-Continue pattern Invoke-GitRead uses, because a
    bare `2>$null` on a native call under a caller's ErrorActionPreference 'Stop' turns git's stderr
    into a terminating error on Windows PowerShell 5.1. Loaded by gate-lib.ps1 and secret-scan-lib.ps1,
    and mirrored with them into every consumer's plugin cache. Pure ASCII.
#>

if (-not (Get-Command -Name Test-FunctionDefined -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'command-probe-lib.ps1') }

function Read-TrunkBaseGit {
    <# One git read for this lib: the trimmed first non-empty line of stdout, or $null when git exits
       non-zero or cannot run. #>
    param([Parameter(Mandatory)][string]$RepoRoot, [Parameter(Mandatory)][string[]]$GitArgs)
    $prevEap = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $output = & git -C $RepoRoot @GitArgs 2>$null
        $code = $LASTEXITCODE
    } catch {
        return $null
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($code -ne 0) { return $null }
    $first = @($output | Where-Object { "$_".Trim() }) | Select-Object -First 1
    if ($null -eq $first) { return '' }
    return "$first".Trim()
}

function Resolve-TrunkMergeBase {
    <#
        Returns [pscustomobject]@{ TrunkName; Base; MergeBase; Reason }.
          TrunkName  the trunk's name ('main' unless Get-TrunkBranchName says otherwise).
          Base       the ref used: 'origin/<trunk>' or '<trunk>', '' when neither names a commit.
          MergeBase  the merge-base commit of HEAD and Base, '' when there is none.
          Reason     '' on success; otherwise why MergeBase is empty.
    #>
    param([Parameter(Mandatory)][string]$RepoRoot)
    $out = [pscustomobject]@{ TrunkName = 'main'; Base = ''; MergeBase = ''; Reason = '' }
    if (Test-FunctionDefined 'Get-TrunkBranchName') {
        try { $named = "$(Get-TrunkBranchName)".Trim(); if ($named) { $out.TrunkName = $named } } catch { }
    }
    $trunk = $out.TrunkName
    foreach ($candidate in @("origin/$trunk", $trunk)) {
        $ref = Read-TrunkBaseGit -RepoRoot $RepoRoot -GitArgs @('rev-parse', '--verify', '--quiet', "$candidate^{commit}")
        if (-not $ref) { continue }
        $out.Base = $candidate
        $mb = Read-TrunkBaseGit -RepoRoot $RepoRoot -GitArgs @('merge-base', 'HEAD', $candidate)
        if ($mb) { $out.MergeBase = $mb } else { $out.Reason = "HEAD and $candidate share no merge-base" }
        return $out
    }
    $out.Reason = "no trunk ref ('origin/$trunk' or '$trunk')"
    return $out
}
