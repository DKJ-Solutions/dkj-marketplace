<#
.SYNOPSIS
    One-off: rename the specialist team family 'dkj-subagents' -> 'dkj-specialists' in this tree
    (#4618 step 2). Kept for the record, the way #1698 and #3660 kept theirs.

.DESCRIPTION
    Run from the repo root on a clean branch:

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/maintenance/rename-team-family.ps1 [-DryRun]

    THE MECHANICAL HALF ONLY. It does two things and nothing else:

      1. git mv of every tracked path that carries a family name: the umbrella folder
         plugins/dkj-subagents/ and each dkj-subagents-<team> folder in it, this repo's own seam
         .dkj/dkj-subagents/, and every 'subagent-shared' path (the shared agent-def blocks move to
         'specialist-shared' in the same pass, so they never need a second rename).
      2. A text replace of 'dkj-subagents' -> 'dkj-specialists' and 'subagent-shared' ->
         'specialist-shared' across the tracked text files.

    WHAT IT LEAVES ALONE, AND WHY:

      - .dkj/dkj-repo-workflow/releases/ and .dkj/dkj-repo-workflow/CHANGELOG.md: history is not
        rewritten. A release note says what that release shipped, under the name it shipped under.
      - consumers/*.json: each record describes a consumer as it IS. Step 4 migrates the consumers and
        updates their records in the same movement.
      - This repo's branch documents (.dkj/dkj-repo-workflow/<branch>.md): they narrate the rename.
      - Any LINE that already names 'dkj-specialists': that is step 1's compatibility code, which names
        both spellings on purpose (Get-TeamFamilyNames, the seam probes, their tests). Blindly
        replacing it would turn "accept both" into "accept the new one twice". Those lines are the
        hand-written half of step 2.
      - This script itself.

    BYTES ARE KEPT. Each file is read as bytes, decoded as UTF-8 (a BOM is noted and written back),
    and only the matched names change, so line endings and encoding survive. A file that is not valid
    UTF-8 is skipped and named, rather than rewritten through a code page.

    -DryRun prints what would move and how many names each file would change, and writes nothing.
#>
[CmdletBinding()]
param(
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'

$top = (& git rev-parse --is-inside-work-tree --show-cdup 2>$null)
if ($LASTEXITCODE -ne 0) { throw 'Not inside a git work tree.' }
$cdup = @($top)[1]
$repoRoot = (Resolve-Path -LiteralPath (Join-Path (Get-Location).Path ([string]$cdup))).Path
Set-Location -LiteralPath $repoRoot

$self = 'scripts/maintenance/rename-team-family.ps1'
$excludePrefixes = @('.dkj/dkj-repo-workflow/releases/')
$excludeExact = @('.dkj/dkj-repo-workflow/CHANGELOG.md', $self)

function Test-Excluded {
    param([string]$Path)
    if ($excludeExact -contains $Path) { return $true }
    foreach ($p in $excludePrefixes) { if ($Path.StartsWith($p)) { return $true } }
    if ($Path -match '^consumers/[^/]+\.json$') { return $true }
    # Branch documents: one file per branch, directly in .dkj/dkj-repo-workflow/, named <prefix>-<rest>.md.
    if ($Path -match '^\.dkj/dkj-repo-workflow/(feat|fix|docs)-[^/]+\.md$') { return $true }
    return $false
}

function Convert-FamilyName {
    param([string]$Text)
    return ($Text -replace 'dkj-subagents', 'dkj-specialists') -replace 'subagent-shared', 'specialist-shared'
}

# --- 1. Paths ---------------------------------------------------------------------------------------
# Deepest first is not needed: git mv of a directory carries its children, so move the directories that
# carry a name, outermost first, then any file whose own leaf carries one.
$moves = New-Object System.Collections.Generic.List[object]
$dirMoves = @(
    @{ From = 'plugins/dkj-subagents'; To = 'plugins/dkj-specialists' },
    @{ From = '.dkj/dkj-subagents'; To = '.dkj/dkj-specialists' }
)
foreach ($m in $dirMoves) { if (Test-Path -LiteralPath $m.From -PathType Container) { $moves.Add($m) } }

Write-Host "== rename-team-family (#4618 step 2)$(if ($DryRun) { ' -- DRY RUN' }) ==" -ForegroundColor Cyan

foreach ($m in $moves) {
    Write-Host "  git mv $($m.From) -> $($m.To)"
    if (-not $DryRun) { & git mv -- $m.From $m.To; if ($LASTEXITCODE -ne 0) { throw "git mv failed: $($m.From)" } }
}

# Inside the moved umbrella, each team folder and every other path segment that carries a name.
$tracked = @(& git -c core.quotePath=false ls-files)
$renamed = @{}
foreach ($path in $tracked) {
    $segments = $path -split '/'
    for ($i = 0; $i -lt $segments.Count; $i++) {
        if ($segments[$i] -match 'dkj-subagents|subagent-shared') {
            $from = ($segments[0..$i] -join '/')
            if ($renamed.ContainsKey($from)) { break }
            if (Test-Excluded -Path $path) { break }
            $to = (($segments[0..($i - 1)] -join '/') + '/' + (Convert-FamilyName -Text $segments[$i])).TrimStart('/')
            if ($i -eq 0) { $to = Convert-FamilyName -Text $segments[0] }
            $renamed[$from] = $to
            Write-Host "  git mv $from -> $to"
            if (-not $DryRun) { & git mv -- $from $to; if ($LASTEXITCODE -ne 0) { throw "git mv failed: $from" } }
            break
        }
    }
}

# --- 2. Text ----------------------------------------------------------------------------------------
$utf8 = New-Object System.Text.UTF8Encoding($false, $true)
$tracked = if ($DryRun) { @(& git -c core.quotePath=false ls-files) } else { @(& git -c core.quotePath=false ls-files) }
$binaryExt = @('.png', '.jpg', '.jpeg', '.gif', '.ico', '.webp', '.woff', '.woff2', '.ttf', '.otf', '.pdf', '.zip')
$filesChanged = 0
$namesChanged = 0
$skipped = New-Object System.Collections.Generic.List[string]
foreach ($path in $tracked) {
    if (Test-Excluded -Path $path) { continue }
    if ($binaryExt -contains ([System.IO.Path]::GetExtension($path).ToLowerInvariant())) { continue }
    $full = Join-Path $repoRoot ($path -replace '/', '\')
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    $bytes = [System.IO.File]::ReadAllBytes($full)
    $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
    $offset = if ($bom) { 3 } else { 0 }
    try { $text = $utf8.GetString($bytes, $offset, $bytes.Length - $offset) } catch { $skipped.Add($path); continue }
    if ($text -notmatch 'dkj-subagents|subagent-shared') { continue }

    # Line by line, keeping each line's own terminator, so a line naming the new spelling stays whole.
    $lines = [regex]::Split($text, '(?<=\n)')
    $count = 0
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $line = $lines[$i]
        if ($line -notmatch 'dkj-subagents|subagent-shared') { continue }
        if ($line -match 'dkj-specialists') { continue }
        $count += ([regex]::Matches($line, 'dkj-subagents|subagent-shared')).Count
        $lines[$i] = Convert-FamilyName -Text $line
    }
    if ($count -eq 0) { continue }
    $filesChanged++
    $namesChanged += $count
    if ($DryRun) { Write-Host ("  {0,4}  {1}" -f $count, $path) -ForegroundColor DarkGray; continue }
    $outText = -join $lines
    $out = $utf8.GetBytes($outText)
    if ($bom) { $out = [byte[]](@(0xEF, 0xBB, 0xBF) + $out) }
    [System.IO.File]::WriteAllBytes($full, $out)
}

Write-Host "  text: $namesChanged name(s) in $filesChanged file(s)$(if ($DryRun) { ' would change' } else { ' changed' })."
foreach ($s in $skipped) { Write-Host "  [SKIP] not valid UTF-8, left as is: $s" -ForegroundColor Yellow }
Write-Host '  Left for the hand-written half: lines naming both spellings, consumers/*.json, history, branch documents.'
