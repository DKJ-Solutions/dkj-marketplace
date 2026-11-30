<#
.SYNOPSIS
    Moves a consumer's specialists seam from .claude/specialists/ to .dkj/dkj-specialists/ (#4607) and
    repoints what addresses it: the CLAUDE.md import, the repo-config roster path and the relative
    markdown links the move breaks.

.DESCRIPTION
    WHY IT MOVES. '.claude/' is a Claude Code protected path: every write there prompts under 'default'
    and 'acceptEdits', and no allow rule can pre-approve it. The seam's lenses and roster are edited
    often (measured in the source repo: about four commits a day over 90 days), so each edit paid that
    prompt. Nothing about the seam needs '.claude/' -- it loads through an '@'-import, which resolves from
    any path -- so it moves to '.dkj/dkj-specialists/', the '.dkj/<plugin>/' home #3870 adopted.

    WHAT IT DOES, in this order, and only where the old folder exists and the new one does not:
      1. Moves .claude/specialists/ to .dkj/dkj-specialists/ -- 'git mv' where the folder is tracked, so
         history follows, and a plain move where it is not. The folder keeps its depth (two levels below
         the root), so the '@lenses/...' imports, a link between two files inside it and a link to the
         repo root all still resolve. Step 4 repairs the links that do not.
      2. Replaces the line '@.claude/specialists/SPECIALISTS.md' in CLAUDE.md with
         '@.dkj/dkj-specialists/SPECIALISTS.md'. Only that exact line, trimmed; prose that mentions the old
         folder is history, not an address, and is left alone.
      3. Repoints a QUOTED '.claude/specialists/...' path on a code line of scripts/repo-config.ps1 (the
         Get-RosterPath answer). A path inside a comment is left alone, for the reason #3885 measured:
         rewriting a comment that records an earlier value makes it claim a value that was never set.
      4. Repoints the relative markdown links the move breaks (#4643, seam-links.ps1 beside this script),
         in every markdown file git tracks or would track: a link from OUTSIDE the folder into it, and a
         link from INSIDE it out to a sibling under '.claude/' ('../../rules/this-repo.md' becomes
         '../../../.claude/rules/this-repo.md'). Link targets only, outside code fences; prose that names
         the old folder is history and stays. Planned before the move, written after it.
      5. Names, and never writes, a line that still mentions the old folder in .claude/settings.json,
         .claude/settings.local.json or .gitignore: a permission pattern is the owner's call.

    A DRY RUN UNLESS -Apply. It never commits, pushes or touches a branch: the move is committed by the
    repo owner on a branch, like every other change. A repo that holds BOTH folders is mid-move by hand,
    and is refused rather than merged, because merging two trees nobody has compared is not a mechanical
    act. Until a consumer runs this, every shared reader still finds the old folder (Get-SeamPaths falls
    back to it), so nothing breaks in the meantime.

    Exit code: 0 on a move, a dry run or nothing to do; 1 when the move was refused or failed.

.PARAMETER Apply
    Make the changes. Without it the run only says what it would do.

.PARAMETER ConsumerPathOverride
    (Optional, for tests) Use this path as the repo root instead of the dual-context default.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File "${CLAUDE_PLUGIN_ROOT}/skills/sync-roster/move-seam.ps1" -Apply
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

# The target is the team family's CURRENT name (#4618), so it swaps with Get-TeamFamilyNames rather than
# with a literal here: a seam moved out of .claude/ lands straight under the name the readers prefer.
. (Join-Path $PSScriptRoot '..\..\scripts\lib\check-report-lib.ps1')
$family = (Get-TeamFamilyNames).Current
$oldRel = '.claude/specialists'
$newRel = ".dkj/$family"
$oldAbs = Join-Path $repoRoot '.claude\specialists'
$newAbs = Join-Path $repoRoot ".dkj\$family"

Write-Host "== move-seam -- $repoRoot ==" -ForegroundColor Cyan
if (-not $Apply) { Write-Host '   DRY RUN -- nothing will be changed. Re-run with -Apply to act.' -ForegroundColor Yellow }

$hasOld = Test-Path -LiteralPath $oldAbs -PathType Container
$hasNew = Test-Path -LiteralPath $newAbs
if (-not $hasOld) {
    if ($hasNew) { Write-Host "  [OK]      the seam already sits in $newRel/ -- nothing to move." -ForegroundColor Green }
    else         { Write-Host "  [OK]      no $oldRel/ here -- nothing to move." -ForegroundColor Green }
    exit 0
}
if ((Get-Item -LiteralPath $oldAbs -Force).Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    # A junction or symlink: the recursive walk below would follow it out of the repo (the bootstrap's own
    # guard, #2540). Moving a link is a decision about its target, which is not this script's to make.
    Write-Host "  [REFUSED] $oldRel/ is a junction or symlink -- move its target by hand." -ForegroundColor Red
    exit 1
}
if ($hasNew) {
    Write-Host "  [REFUSED] both $oldRel/ and $newRel/ exist -- a move by hand is under way. Merge the two by hand, then remove $oldRel/." -ForegroundColor Red
    exit 1
}

# 4 is planned here, before the folder moves, because a link is resolved against where its file sits NOW.
. (Join-Path $PSScriptRoot '..\..\scripts\lib\fence-lib.ps1')
. (Join-Path $PSScriptRoot 'seam-links.ps1')
$linkPlan = @(Get-SeamLinkPlan -RepoRoot $repoRoot -OldRel $oldRel -NewRel $newRel)

# 1. The folder.
if ($Apply) {
    $parent = Split-Path -Path $newAbs -Parent
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Force -Path $parent | Out-Null }
    $tracked = @(& git -C $repoRoot ls-files -- $oldRel)
    if ($tracked.Count -gt 0) {
        & git -C $repoRoot mv -- $oldRel $newRel
        if ($LASTEXITCODE -ne 0) {
            Write-Host "  [ERROR]   could not move $oldRel/ to $newRel/ (git mv exited $LASTEXITCODE). Nothing else was written." -ForegroundColor Red
            exit 1
        }
        # Untracked files left behind by a tracked move (an ignored or new lens) follow by hand.
        if (Test-Path -LiteralPath $oldAbs -PathType Container) {
            foreach ($item in @(Get-ChildItem -LiteralPath $oldAbs -Recurse -File -Force)) {
                $rel = $item.FullName.Substring($oldAbs.Length).TrimStart('\', '/')
                $dest = Join-Path $newAbs $rel
                $destDir = Split-Path -Path $dest -Parent
                if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Force -Path $destDir | Out-Null }
                if (-not (Test-Path -LiteralPath $dest)) { Move-Item -LiteralPath $item.FullName -Destination $dest }
            }
            if (@(Get-ChildItem -LiteralPath $oldAbs -Recurse -File -Force).Count -eq 0) { Remove-Item -LiteralPath $oldAbs -Recurse -Force }
        }
    } else {
        Move-Item -LiteralPath $oldAbs -Destination $newAbs
    }
    Write-Host "  [moved]   $oldRel/ -> $newRel/" -ForegroundColor Green
} else {
    Write-Host "  [move]    $oldRel/ -> $newRel/" -ForegroundColor Yellow
}

# 2. The CLAUDE.md import line, exact and trimmed.
$claudeMd = Join-Path $repoRoot 'CLAUDE.md'
$oldImport = "@$oldRel/SPECIALISTS.md"
$newImport = "@$newRel/SPECIALISTS.md"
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
        Write-Host "  [skip]    CLAUDE.md carries no '$oldImport' line -- nothing to repoint there." -ForegroundColor Gray
    }
}

# 3. The repo-config roster path: a quoted '.claude/specialists/' on a code line only (#3885).
$config = Join-Path $repoRoot 'scripts\repo-config.ps1'
if (Test-Path -LiteralPath $config -PathType Leaf) {
    $text = [System.IO.File]::ReadAllText($config, [System.Text.Encoding]::UTF8)
    $nl = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
    $lines = $text -split "\r?\n"
    $inBlock = $false
    $hits = 0
    $rx = "(['" + '"' + "])\.claude[/\\]specialists[/\\]"
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $t = $lines[$i].TrimStart()
        if ($inBlock) { if ($t.Contains('#>')) { $inBlock = $false }; continue }
        if ($t.StartsWith('<#')) { if (-not $t.Contains('#>')) { $inBlock = $true }; continue }
        if ($t.StartsWith('#')) { continue }
        if ($lines[$i] -match $rx) { $lines[$i] = $lines[$i] -replace $rx, "`${1}$newRel/"; $hits++ }
    }
    if ($hits -gt 0) {
        if ($Apply) { [System.IO.File]::WriteAllText($config, ($lines -join $nl), $Utf8NoBom) }
        $verb = if ($Apply) { '[rewrote] ' } else { '[rewrite] ' }
        Write-Host "  $verb scripts/repo-config.ps1: $hits path(s) under $oldRel/ -> $newRel/" -ForegroundColor $(if ($Apply) { 'Green' } else { 'Yellow' })
    }
}

# 4. The relative markdown links the move breaks (#4643): into the folder from outside it, and out of it
#    to a sibling under .claude/. Link targets only; prose naming the old folder is history and stays.
if ($linkPlan.Count -gt 0) {
    [void](Invoke-SeamLinkPlan -Plan $linkPlan -RepoRoot $repoRoot -OldRel $oldRel -NewRel $newRel -Apply:$Apply)
} else {
    Write-Host "  [skip]    no markdown link the move would break." -ForegroundColor Gray
}

# 5. What still names the old folder and is not an address this script repairs: named, never written.
#    A permission pattern is the owner's call, and a .gitignore line for a folder that is gone is harmless.
foreach ($leftover in @('.claude\settings.json', '.claude\settings.local.json', '.gitignore')) {
    $p = Join-Path $repoRoot $leftover
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { continue }
    $n = @([System.IO.File]::ReadAllLines($p) | Where-Object { $_ -match '\.claude[/\\]specialists' }).Count
    if ($n -gt 0) {
        Write-Host "  [note]    $($leftover -replace '\\', '/') still names $oldRel/ on $n line(s) -- now pointless; tidy it by hand." -ForegroundColor Gray
    }
}

if ($Apply) { Write-Host '  Commit the move on a branch.' -ForegroundColor Gray }
exit 0
