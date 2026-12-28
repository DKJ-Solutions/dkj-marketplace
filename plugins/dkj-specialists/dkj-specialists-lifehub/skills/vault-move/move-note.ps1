<#
.SYNOPSIS
    Moves a note or a dossier subtree inside a markdown vault and rewrites every wikilink that carried
    the old path (#4763).

.DESCRIPTION
    Ian (04-03) has no shell, so he cannot move a file: with Read/Write/Edit alone a move becomes a copy
    that leaves the original behind, a duplicate name (#4504). His deliverable names the move
    ("move <from> -> <to>") and the main thread runs this one script.

    What it does, in order:
      1. Refuses (exit 1, nothing changed) a path outside the vault root, a missing source, an
         existing destination, a destination inside the source, or a file move whose source or
         destination is not a .md path. It never overwrites and never deletes anything other than
         via the move.
      2. Creates the destination's parent folder when it is missing.
      3. Moves the file, or the folder with its whole subtree.
      4. Rewrites every wikilink in every .md file under the vault (the moved subtree included)
         whose target is the old path, or under the old folder: [[old/path]], [[old/path|alias]],
         [[old/path#heading]], [[old/path.md]], the table-cell form [[old/path\|alias]] and the
         embeds ![[...]]; and every HTML internal link, data-href="old/path" and href="old/path",
         keeping a URL-encoded href (old%20path) encoded (#4812). The path match is
         case-insensitive and the rest of the link stays as written. A bare-name link [[Name]]
         with no folder is left alone: the vault resolves it by name. Folders whose name starts with
         a dot (.obsidian, .trash) are not scanned.
      5. Writes a rewritten file as UTF-8 without a BOM, keeping its line endings byte for byte;
         a file with no matching link is not touched. A note whose path is past 260 characters is
         read and written like any other, under Windows PowerShell 5.1 too (#5436).

    Prints each moved item, each rewritten file with its link count, then a summary. With -DryRun it
    changes nothing and says so. Exit 0 on success, 1 on a refusal.

.PARAMETER VaultRoot
    The vault's absolute folder.

.PARAMETER From
    Vault-relative path of a .md file, or of a folder (a dossier subtree).

.PARAMETER To
    Vault-relative destination: a .md path for a file, a folder path for a folder.

.PARAMETER DryRun
    Report what would move and be rewritten; change nothing.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File move-note.ps1 -VaultRoot 'D:\Vault' -From 'Dossiers/Health.md' -To 'Dossiers/2026/Health.md' -DryRun
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$VaultRoot,
    [Parameter(Mandatory)][string]$From,
    [Parameter(Mandatory)][string]$To,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'

function Stop-Refused {
    param([string]$Message)
    Write-Host "REFUSED: $Message"
    exit 1
}

function ConvertTo-VaultRel {
    param([string]$Path)
    return ($Path -replace '\\', '/').Trim('/')
}

if (-not [System.IO.Path]::IsPathRooted($VaultRoot)) { Stop-Refused "VaultRoot must be an absolute path: $VaultRoot" }
if (-not (Test-Path -LiteralPath $VaultRoot -PathType Container)) { Stop-Refused "vault root is not a folder: $VaultRoot" }
$root = [System.IO.Path]::GetFullPath($VaultRoot).TrimEnd('\', '/')
$sep = [string][System.IO.Path]::DirectorySeparatorChar

# The path a .NET file call is given (#5436). Windows PowerShell 5.1 hits MAX_PATH (260) in
# ReadAllText/WriteAllText, so a note deeper than that stopped the scan of every later run, and stopped a
# folder move halfway through its rewrites with the folder already moved. On Windows the call gets the
# extended-length form (\\?\, or \\?\UNC\ for a share), which .NET Framework 4.6.2+ accepts without the
# long-path registry key; the path is already full and normalised, which that form requires. Elsewhere
# the path is returned unchanged. Only the call is changed: what is printed stays the plain path.
function Get-IoPath {
    param([string]$Path)
    if ($sep -ne '\' -or $Path.StartsWith('\\?\')) { return $Path }
    if ($Path.StartsWith('\\')) { return '\\?\UNC\' + $Path.Substring(2) }
    return '\\?\' + $Path
}

$fromRel = ConvertTo-VaultRel $From
$toRel = ConvertTo-VaultRel $To
if ($fromRel -eq '' -or $toRel -eq '') { Stop-Refused 'From and To must not be empty.' }
foreach ($p in @($fromRel, $toRel)) {
    if ([System.IO.Path]::IsPathRooted($p) -or ($p -split '/') -contains '..') { Stop-Refused "path is not vault-relative or leaves the vault: $p" }
}

function Resolve-InVault {
    param([string]$Rel)
    $full = [System.IO.Path]::GetFullPath((Join-Path $root ($Rel -replace '/', $sep)))
    if (-not $full.StartsWith($root + $sep, [System.StringComparison]::OrdinalIgnoreCase)) { Stop-Refused "path is outside the vault root: $Rel" }
    return $full
}
$fromFull = Resolve-InVault $fromRel
$toFull = Resolve-InVault $toRel

if (-not (Test-Path -LiteralPath $fromFull)) { Stop-Refused "source does not exist: $fromRel" }
if (Test-Path -LiteralPath $toFull) { Stop-Refused "destination already exists (nothing is overwritten): $toRel" }
$isFolder = Test-Path -LiteralPath $fromFull -PathType Container
if ($isFolder) {
    if (($toFull + $sep).StartsWith($fromFull + $sep, [System.StringComparison]::OrdinalIgnoreCase)) { Stop-Refused 'destination is inside the source folder.' }
}
else {
    if (-not $fromRel.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) { Stop-Refused "a file source must be a .md note: $fromRel" }
    if (-not $toRel.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) { Stop-Refused "a file destination must be a .md path: $toRel" }
}

# The link pattern. A file target may carry .md; a folder target is a prefix followed by '/'.
$utf8 = New-Object System.Text.UTF8Encoding($false)
if ($isFolder) {
    $pattern = '(\[\[)' + [regex]::Escape($fromRel) + '(?=/)'
    $newText = $toRel
}
else {
    # '\' admits the escaped pipe of a link inside a table cell, [[old\|alias]] (#4812).
    $pattern = '(\[\[)' + [regex]::Escape($fromRel.Substring(0, $fromRel.Length - 3)) + '(\.md)?(?=[\]|#^\\])'
    $newText = $toRel.Substring(0, $toRel.Length - 3)
}
$regex = New-Object System.Text.RegularExpressions.Regex($pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
$evaluator = [System.Text.RegularExpressions.MatchEvaluator] {
    param($m)
    if ($isFolder) { return $m.Groups[1].Value + $newText }
    return $m.Groups[1].Value + $newText + $m.Groups[2].Value
}

# HTML internal links (#4812): data-href="old" and href="old", as Obsidian or an import writes them.
# An href may carry the path URL-encoded; each written form is rewritten into the same form.
function ConvertTo-UrlPath {
    param([string]$Path)
    return (@($Path -split '/' | ForEach-Object { [System.Uri]::EscapeDataString($_) }) -join '/')
}
$oldBase = if ($isFolder) { $fromRel } else { $fromRel.Substring(0, $fromRel.Length - 3) }
$htmlForms = @(
    [pscustomobject]@{ Old = $oldBase; New = $newText },
    [pscustomobject]@{ Old = (ConvertTo-UrlPath $oldBase); New = (ConvertTo-UrlPath $newText) },
    [pscustomobject]@{ Old = ($oldBase -replace ' ', '%20'); New = ($newText -replace ' ', '%20') }
)
$seenForms = @{}
$htmlForms = @($htmlForms | Where-Object { $k = $_.Old.ToLowerInvariant(); if ($seenForms.ContainsKey($k)) { $false } else { $seenForms[$k] = $true; $true } })
$htmlAlt = (@($htmlForms | ForEach-Object { [regex]::Escape($_.Old) }) -join '|')
$htmlTail = if ($isFolder) { '(?=/)' } else { '(?<md>\.md)?(?=\k<q>|#)' }
$htmlPattern = '(?<pre>\b(?:data-)?href=(?<q>["' + "'" + ']))(?<p>' + $htmlAlt + ')' + $htmlTail
$htmlRegex = New-Object System.Text.RegularExpressions.Regex($htmlPattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
$htmlEvaluator = [System.Text.RegularExpressions.MatchEvaluator] {
    param($m)
    $written = $m.Groups['p'].Value
    $form = @($htmlForms | Where-Object { $_.Old -ieq $written })[0]
    return $m.Groups['pre'].Value + $form.New + $m.Groups['md'].Value
}

# Every .md file under the vault (read before the move), skipping dot-folders.
$files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md' -Force | Where-Object {
        $parts = @(($_.FullName.Substring($root.Length + 1)) -split '[\\/]')
        $dirs = if ($parts.Count -gt 1) { $parts[0..($parts.Count - 2)] } else { @() }
        -not ($dirs | Where-Object { $_.StartsWith('.') })
    })

$mode = if ($DryRun) { 'DRY RUN (nothing is changed)' } else { 'MOVE' }
Write-Host "vault-move: $mode"
Write-Host "  $fromRel -> $toRel"

$rewrites = @()
foreach ($f in $files) {
    $text = [System.IO.File]::ReadAllText((Get-IoPath $f.FullName))
    $count = $regex.Matches($text).Count + $htmlRegex.Matches($text).Count
    if ($count -eq 0) { continue }
    $newBody = $htmlRegex.Replace($regex.Replace($text, $evaluator), $htmlEvaluator)
    $rewrites += [pscustomobject]@{ Old = $f.FullName; Text = $newBody; Count = $count }
}

# Where a file lives after the move.
function Get-NewLocation {
    param([string]$OldFull)
    if ($isFolder) {
        if ($OldFull.StartsWith($fromFull + $sep, [System.StringComparison]::OrdinalIgnoreCase)) { return $toFull + $OldFull.Substring($fromFull.Length) }
    }
    elseif ($OldFull -ieq $fromFull) { return $toFull }
    return $OldFull
}

$movedCount = 1
if ($isFolder) { $movedCount = @(Get-ChildItem -LiteralPath $fromFull -Recurse -File -Force).Count }

if (-not $DryRun) {
    $parent = Split-Path -Parent $toFull
    if (-not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
    Move-Item -LiteralPath $fromFull -Destination $toFull
}
$kind = if ($isFolder) { ' (folder subtree)' } else { '' }
Write-Host "moved: $movedCount file(s)$kind"

$links = 0
foreach ($r in $rewrites) {
    $target = Get-NewLocation $r.Old
    if (-not $DryRun) { [System.IO.File]::WriteAllText((Get-IoPath $target), $r.Text, $utf8) }
    $links += $r.Count
    $shown = $target.Substring($root.Length + 1) -replace '\\', '/'
    Write-Host "rewrote: $shown ($($r.Count) link(s))"
}
$tail = if ($DryRun) { ' [dry run: nothing changed]' } else { '' }
Write-Host "summary: $movedCount file(s) moved, $($rewrites.Count) file(s) rewritten, $links link(s) updated$tail"
exit 0
