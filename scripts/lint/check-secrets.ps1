<#
.SYNOPSIS
    Gate: do this branch's own commits carry a secret? A pinned gitleaks scan of merge-base..HEAD
    (issue #5116).

.DESCRIPTION
    Runs from Invoke-WorkflowGates (gate-lib.ps1), so open-pr runs it before every push, and from CI.
    The mechanics -- the pin, the fetch, the range, the allowlist seam -- are in secret-scan-lib.ps1.

    EXIT CODES
        0  the branch's commits are clean, or HEAD has no commits of its own to scan;
           and, WITHOUT -Strict, when no verified gitleaks binary could be had (said as a [WARNING]):
           a machine offline must not lose its whole gate to a download, and CI runs this -Strict.
           The same holds for a repo with no trunk ref to measure the branch against (a fresh clone
           that never fetched, a trunk the repo-config does not name): a scan that could not run is
           not a finding, and it says so.
        1  a finding (each printed without its secret), a scan that failed, a -Base that names no
           commit, or -- under -Strict -- no verified binary or no trunk ref.

    A FINDING THAT IS NOT A SECRET is answered in the repo, never by skipping the gate: an entry in
    Get-SecretScanAllowlist (scripts/repo-config.ps1) with its reason, the finding's fingerprint in a
    .gitleaksignore at the repo root, or a `gitleaks:allow` comment on the line. A REAL ONE is rotated
    first -- it is in the branch's history, and a push publishes it -- and then removed from that history.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/lint/check-secrets.ps1

    Pure ASCII, per this repo's script-layer convention.

.PARAMETER Strict
    Fail when the scan cannot run (no verified gitleaks binary, no trunk ref), instead of warning. CI
    passes it.

.PARAMETER Base
    Scan from this commit instead of merge-base(HEAD, origin/<trunk>).

.PARAMETER TrustedRoot
    Read the scan's trusted half -- scripts/repo-config.ps1 (Get-SecretScanAllowlist, the trunk name) and
    .gitleaksignore -- from this tree instead of from the one being scanned (issue #5120). CI passes a
    worktree of the base ref here and runs THIS script from that worktree too, so the gitleaks pin and
    secret-scan-lib.ps1 come from the base ref as well: a branch can no longer loosen its own scan. The
    scanned repo is still the current checkout (or -RootOverride). Locally it is left out, and the branch's
    own tree is read, as open-pr runs it.

.PARAMETER RootOverride
    Repo root to operate on, for the test suite. A consumer never types this.

.PARAMETER BinaryOverride
    A gitleaks executable to use instead of the pinned, fetched one, for the test suite.
#>
[CmdletBinding()]
param(
    [switch]$Strict,
    [string]$Base = '',
    [string]$TrustedRoot = '',
    [string]$RootOverride = '',
    [string]$BinaryOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\ref-print-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\secret-scan-lib.ps1')

$repoRoot = if ($RootOverride) { $RootOverride } elseif ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else {
    $p = (Get-GitTopLevelPath).Path
    if ($p) { $p } else { '' }
}
if (-not $repoRoot) {
    Write-Host '[ERROR] secret scan: could not tell which repo to scan, and a gate must not pass on that.' -ForegroundColor Red
    Write-Host '        Run this from inside the checkout, or pass -RootOverride "<path>".'
    exit 1
}

if ($TrustedRoot -and -not (Test-Path -LiteralPath $TrustedRoot -PathType Container)) {
    Write-Host '[ERROR] secret scan: -TrustedRoot names no directory, and a gate must not fall back to the scanned tree on that.' -ForegroundColor Red
    exit 1
}
$configRoot = if ($TrustedRoot) { $TrustedRoot } else { $repoRoot }
if ($TrustedRoot) { Write-Host 'secret scan: the allowlist and .gitleaksignore are read from -TrustedRoot, not from the scanned tree.' -ForegroundColor DarkGray }

# Two plain assignments rather than one off $configRoot: trusted-tree-seam.tests.ps1 explains every
# '. $var' by a Join-Path off a root it knows, and fails closed on one it cannot.
$repoConfig = Join-Path $repoRoot 'scripts\repo-config.ps1'
if ($TrustedRoot) { $repoConfig = Join-Path $TrustedRoot 'scripts\repo-config.ps1' }
if (Test-Path -LiteralPath $repoConfig -PathType Leaf) {
    try { . $repoConfig } catch { Write-Warning "scripts/repo-config.ps1 failed to load ($(Format-SafeProseToken -Value $_.Exception.Message)) -- the scan runs with no allowlist and the trunk 'main'." }
}

# THE RANGE FIRST: a HEAD on the trunk has nothing of its own, and needs no binary to say so.
$range = Get-SecretScanBase -RepoRoot $repoRoot
if ($Base) {
    $baseCommit = Invoke-SecretScanGit -RepoRoot $repoRoot -GitArgs @('rev-parse', '--verify', '--quiet', "$Base^{commit}")
    if (-not $baseCommit) {
        Write-Host "[ERROR] secret scan: -Base '$(Get-DisplayRef -Ref $Base)' does not name a commit." -ForegroundColor Red
        exit 1
    }
    $range.Base = $baseCommit
    $range.Trunk = '-Base'
}
if (-not $range.Base) {
    if ($Strict) {
        Write-Host "[ERROR] secret scan: $($range.Reason) -- nothing to scan from." -ForegroundColor Red
        Write-Host '        -Strict: a gate that could not run has not passed. Fetch the trunk, or pass -Base <commit>.'
        exit 1
    }
    Write-Host "[WARNING] secret scan NOT RUN: $($range.Reason)." -ForegroundColor Yellow
    Write-Host '          Fetch the trunk (git fetch origin), or pass -Base <commit>; CI scans the branch before the merge.' -ForegroundColor Yellow
    exit 0
}
$commitCount = "$(Invoke-SecretScanGit -RepoRoot $repoRoot -GitArgs @('rev-list', '--count', "$($range.Base)..$($range.Head)"))"
if ($commitCount -eq '0') {
    Write-Host "[OK] secret scan: HEAD has no commits of its own past $(Get-DisplayRef -Ref $range.Trunk) -- nothing to scan." -ForegroundColor Green
    exit 0
}

$allow = Get-SecretScanAllowlistEntries
foreach ($problem in $allow.Problems) { Write-Warning "Get-SecretScanAllowlist: $problem" }

if ($BinaryOverride) {
    $binary = [pscustomobject]@{ Path = $BinaryOverride; Source = 'override'; Error = '' }
} else {
    $binary = Resolve-GitleaksBinary
}
if (-not $binary.Path) {
    if ($Strict) {
        Write-Host "[ERROR] secret scan: $($binary.Error)." -ForegroundColor Red
        Write-Host '        -Strict: a gate that could not run has not passed.'
        exit 1
    }
    Write-Host "[WARNING] secret scan NOT RUN: $($binary.Error)." -ForegroundColor Yellow
    Write-Host '          The branch is unscanned here; CI scans it before the merge.' -ForegroundColor Yellow
    exit 0
}
$version = (Get-GitleaksPin).Version
if ($binary.Source -eq 'download') { Write-Host "secret scan: fetched gitleaks $version and verified it against the pin." -ForegroundColor DarkGray }

$scan = Invoke-SecretScan -RepoRoot $repoRoot -Binary $binary.Path -Base $range.Base -Head $range.Head -Entries $allow.Entries -IgnoreRoot $configRoot
switch ($scan.Verdict) {
    'clean' {
        Write-Host "[OK] secret scan: $commitCount commit(s) past $(Get-DisplayRef -Ref $range.Trunk) carry no secret (gitleaks $version)." -ForegroundColor Green
        exit 0
    }
    'findings' {
        Write-Host "[ERROR] secret scan: $(@($scan.Findings).Count) finding(s) in the $commitCount commit(s) past $(Get-DisplayRef -Ref $range.Trunk) (gitleaks $version, secrets redacted):" -ForegroundColor Red
        foreach ($f in $scan.Findings) { Write-Host ('        ' + (Format-SecretScanFinding -Finding $f)) -ForegroundColor Red }
        Write-Host '        A REAL secret: rotate it first -- it is in this branch''s history -- then remove it from that history.'
        Write-Host '        NOT a secret: add its fingerprint to .gitleaksignore at the repo root, or an entry with a Reason'
        Write-Host '        to Get-SecretScanAllowlist in scripts/repo-config.ps1. Never skip the gate for it.'
        exit 1
    }
    default {
        Write-Host "[ERROR] secret scan: $($scan.Message)." -ForegroundColor Red
        exit 1
    }
}
