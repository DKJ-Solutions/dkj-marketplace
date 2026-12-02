<#
.SYNOPSIS
    Renames a consumer's roster inclusion from SPECIALISTS.md to dkj-specialists.md (#4708) and repoints
    what addresses it: the CLAUDE.md import, the repo-config roster path and the relative markdown links.

.DESCRIPTION
    WHY IT IS RENAMED. Every other file in the seam folder is lower-case and named after what it is
    ('lenses/specialist-NN-NN-lens.md'); the roster was the one upper-case exception. Named after its folder
    and plugin family, it reads as part of the seam rather than beside it.

    WHY IT HAS TO BE ONE CHANGE. CLAUDE.md imports the roster by path. A rename without the import line
    leaves an '@'-import that resolves to nothing, and Claude Code skips it silently: the whole roster, and
    Chris with it, drops out of every session with no error (the #2224 shape). So the file and every line
    that addresses it move in one run, and the owner commits them together on a branch.

    WHAT IT DOES, in this order, and only where the seam folder holds SPECIALISTS.md and not the new name:
      1. Renames the file -- 'git mv' where it is tracked, so history follows, and a plain rename where not.
      2. Replaces the line '@<seam>/SPECIALISTS.md' in CLAUDE.md with '@<seam>/dkj-specialists.md'. Only
         that exact line, trimmed; prose that mentions the old name is history, not an address.
      3. Repoints a QUOTED '<seam>/SPECIALISTS.md' on a code line of scripts/repo-config.ps1 (the
         Get-RosterPath answer). A comment is left alone (#3885). The shared readers resolve the old value
         anyway (Resolve-SeamRosterPath), so this is tidiness, not a repair.
      4. Repoints every relative markdown link to the old file, in every markdown file git tracks or would
         track, with the same machinery move-seam uses (seam-links.ps1, #4643), the file standing in for
         the folder. A link's anchor is kept.

    The pre-#4607 '.claude/specialists/' seam is not renamed here: move-seam moves it first, and this runs
    after. A DRY RUN UNLESS -Apply. It never commits, pushes or touches a branch. A folder that holds BOTH
    names is mid-rename by hand and is refused, because which of the two is the roster is the owner's call.
    Until a consumer runs this, every shared reader still finds the old name (Get-SeamPaths falls back to
    it), so nothing breaks in the meantime.

    Exit code: 0 on a rename, a dry run or nothing to do; 1 when the rename was refused or failed.

.PARAMETER Apply
    Make the changes. Without it the run only says what it would do.

.PARAMETER ConsumerPathOverride
    (Optional, for tests) Use this path as the repo root instead of the dual-context default.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/sync-roster/rename-roster.ps1" -Apply
#>
[CmdletBinding()]
param(
    [switch]$Apply,
    [string]$ConsumerPathOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

. (Join-Path $PSScriptRoot '..\..\scripts\lib\repo-root-lib.ps1')

$repoRoot = if ($ConsumerPathOverride) { $ConsumerPathOverride }
            elseif ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR }
            else { (Get-GitTopLevelPath).Path }
$repoRoot = (Resolve-Path -LiteralPath $repoRoot).Path

. (Join-Path $PSScriptRoot '..\..\scripts\lib\check-report-lib.ps1')
$seam = Get-SeamPaths -RepoRoot $repoRoot
$oldRel = "$($seam.RelDir)/$($seam.LegacyInclusionName)"
$newRel = "$($seam.RelDir)/$($seam.CanonicalName)"
$oldAbs = Join-Path $seam.Dir $seam.LegacyInclusionName
$newAbs = Join-Path $seam.Dir $seam.CanonicalName

Write-Host "== rename-roster -- $repoRoot ==" -ForegroundColor Cyan
if (-not $Apply) { Write-Host '   DRY RUN -- nothing will be changed. Re-run with -Apply to act.' -ForegroundColor Yellow }

if ($seam.Legacy) {
    Write-Host "  [REFUSED] the seam still sits in $($seam.RelDir)/ -- run move-seam.ps1 -Apply first, then this." -ForegroundColor Red
    exit 1
}
# The names on disk, compared case-sensitively: a hand-made 'Specialists.md' is not the file this renames.
$names = @(if (Test-Path -LiteralPath $seam.Dir -PathType Container) { Get-ChildItem -LiteralPath $seam.Dir -File -Force | ForEach-Object { $_.Name } })
$hasOld = $names -ccontains $seam.LegacyInclusionName
$hasNew = $names -ccontains $seam.CanonicalName
if (-not $hasOld) {
    if ($hasNew) { Write-Host "  [OK]      the roster is already $newRel -- nothing to rename." -ForegroundColor Green }
    else         { Write-Host "  [OK]      no $oldRel here -- nothing to rename." -ForegroundColor Green }
    exit 0
}
if ($hasNew) {
    Write-Host "  [REFUSED] both $oldRel and $newRel exist -- a rename by hand is under way. Keep the one that holds the roster, delete the other, then re-run." -ForegroundColor Red
    exit 1
}
if ((Get-Item -LiteralPath $oldAbs -Force).Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    Write-Host "  [REFUSED] $oldRel is a symlink -- rename its target by hand." -ForegroundColor Red
    exit 1
}

# 4 is planned before the rename, because a link is resolved against where its file sits NOW.
. (Join-Path $PSScriptRoot '..\..\scripts\lib\fence-lib.ps1')
. (Join-Path $PSScriptRoot 'seam-links.ps1')
$linkPlan = @(Get-SeamLinkPlan -RepoRoot $repoRoot -OldRel $oldRel -NewRel $newRel)

# 1. The file.
if ($Apply) {
    $tracked = @(& git -C $repoRoot ls-files -- $oldRel)
    if ($tracked.Count -gt 0) {
        & git -C $repoRoot mv -- $oldRel $newRel
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  [ERROR]   could not rename $oldRel to $newRel (git mv exited $LASTEXITCODE). Nothing else was written." -ForegroundColor Red
            exit 1
        }
    } else {
        Move-Item -LiteralPath $oldAbs -Destination $newAbs
    }
    Write-Host "  [renamed] $oldRel -> $newRel" -ForegroundColor Green
} else {
    Write-Host "  [rename]  $oldRel -> $newRel" -ForegroundColor Yellow
}

# 2. The CLAUDE.md import line, exact and trimmed.
$claudeMd = Join-Path $repoRoot 'CLAUDE.md'
$oldImport = "@$oldRel"
$newImport = "@$newRel"
if (Test-Path -LiteralPath $claudeMd -PathType Leaf) {
    $text = [System.IO.File]::ReadAllText($claudeMd, [System.Text.Encoding]::UTF8)
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = $text -split "\r?\n"
    $hits = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq $oldImport) { $lines[$i] = $lines[$i].Replace($oldImport, $newImport); $hits++ }
    }
    if ($hits -gt 0) {
        if ($Apply) { [System.IO.File]::WriteAllText($claudeMd, ($lines -join $nl), $Utf8NoBom) }
        $verb = if ($Apply) { '[rewrote] ' } else { '[rewrite] ' }
        Write-Host "  $verb CLAUDE.md: $oldImport -> $newImport" -ForegroundColor $(if ($Apply) { 'Green' } else { 'Yellow' })
    } else {
        Write-Host "  [WARN]    CLAUDE.md carries no '$oldImport' line -- check that it imports the roster at all." -ForegroundColor Yellow
    }
}

# 3. The repo-config roster path: a quoted '<seam>/SPECIALISTS.md' on a code line only (#3885).
$config = Join-Path $repoRoot 'scripts\repo-config.ps1'
if (Test-Path -LiteralPath $config -PathType Leaf) {
    $text = [System.IO.File]::ReadAllText($config, [System.Text.Encoding]::UTF8)
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = $text -split "\r?\n"
    $inBlock = $false
    $hits = 0
    $rx = "(['" + '"' + "])" + [regex]::Escape($seam.RelDir).Replace('/', '[/\\]') + '[/\\]' + [regex]::Escape($seam.LegacyInclusionName) + "(['" + '"' + "])"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].TrimStart()
        if ($inBlock) { if ($t.Contains('#>')) { $inBlock = $false }; continue }
        if ($t.StartsWith('<#')) { if (-not $t.Contains('#>')) { $inBlock = $true }; continue }
        if ($t.StartsWith('#')) { continue }
        if ($lines[$i] -cmatch $rx) { $lines[$i] = $lines[$i] -creplace $rx, "`${1}$newRel`${2}"; $hits++ }
    }
    if ($hits -gt 0) {
        if ($Apply) { [System.IO.File]::WriteAllText($config, ($lines -join $nl), $Utf8NoBom) }
        $verb = if ($Apply) { '[rewrote] ' } else { '[rewrite] ' }
        Write-Host "  $verb scripts/repo-config.ps1: $hits path(s) $oldRel -> $newRel" -ForegroundColor $(if ($Apply) { 'Green' } else { 'Yellow' })
    }
}

# 4. The relative markdown links to the old name. Link targets only; prose naming it is history and stays.
if ($linkPlan.Count -gt 0) {
    [void](Invoke-SeamLinkPlan -Plan $linkPlan -RepoRoot $repoRoot -OldRel $oldRel -NewRel $newRel -Apply:$Apply)
} else {
    Write-Host "  [skip]    no markdown link names $oldRel." -ForegroundColor Gray
}

if ($Apply) { Write-Host '  Commit the rename on a branch.' -ForegroundColor Gray }
exit 0
