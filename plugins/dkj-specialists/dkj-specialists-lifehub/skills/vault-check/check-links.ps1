<#
.SYNOPSIS
    Lists the dead wikilinks and the orphan nodes in a markdown vault, read-only (#4773).

.DESCRIPTION
    Onyx (04-04) has no shell, so the orphan and dead-link check his manual describes (#4583) never
    ran on a vault store. His deliverable names the check as owed and the main thread runs this one
    script, as it runs vault-move on Ian's.

    What it reads:
      - Every .md file under the vault root. Folders whose name starts with a dot (.obsidian, .git,
        .trash) and reparse points (a junction may lead outside the vault) are pruned, never walked.
        The frontmatter is the block between a leading '---' line and the next.
      - The strong and the weak link property in each file's frontmatter (-StrongProperty,
        -WeakProperty), top-level keys only. A property holds wikilinks inline ("[[a|A]]",
        ["[[a]]", "[[b]]"]) or as a list on the lines below it; every [[...]] in that block counts,
        the table-escaped "[[a\|A]]" form too.

    What it reports:
      - dead: a wikilink whose target file does not exist. Checked in both link properties, and with
        -AllLinks in the body as well (after the frontmatter, outside fenced code blocks). A target
        resolves, case-insensitively, when the vault holds it at that vault-relative path (with or
        without .md), or, as the vault itself resolves links, at any path ending in it (a bare name
        [[Name]] included); where several files end in it, the shortest path wins. An embed or
        attachment link resolves against any file. Vault text is printed with control characters
        replaced, since it is data.
      - orphan: a node with no live strong link, in or out. A node is a .md file under one of the
        -NodeFolder folders (the whole vault when none is named), never a database's _rules.md, and
        never a named node folder's own folder note (<folder>/<folder>.md, #4818). A
        strong link counts only when it resolves, and a strong link into a node may come from any
        note in the vault. A link from a note to itself does not count.

    Writes nothing. Exit 0 when the vault was read, whatever it found; exit 1 on a refusal (a vault
    root that is not an absolute folder, a node folder that is not in it).

.PARAMETER VaultRoot
    The vault's absolute folder.

.PARAMETER NodeFolder
    Vault-relative folder(s) whose notes are the brain's nodes, comma-separated. Name the brain's
    database folders here: without it every note in the vault is a node, agenda and inbox notes too.

.PARAMETER StrongProperty
    The frontmatter property holding the strong links. Default 'Sterke links'.

.PARAMETER WeakProperty
    The frontmatter property holding the weak links. Default 'Zwakke links'.

.PARAMETER AllLinks
    Also check every wikilink in the body for a dead target, not only the two link properties.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File check-links.ps1 -VaultRoot 'D:\Vault' -NodeFolder 'Brein/Dossiers,Brein/Notities'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$VaultRoot,
    [string]$NodeFolder = '',
    [string]$StrongProperty = 'Sterke links',
    [string]$WeakProperty = 'Zwakke links',
    [switch]$AllLinks
)
$ErrorActionPreference = 'Stop'

function Stop-Refused {
    param([string]$Message)
    Write-Host "REFUSED: $Message"
    exit 1
}

function ConvertTo-VaultRel {
    param([string]$Path)
    return ($Path -replace '\\', '/').Trim().Trim('/')
}

if (-not [System.IO.Path]::IsPathRooted($VaultRoot)) { Stop-Refused "VaultRoot must be an absolute path: $VaultRoot" }
if (-not (Test-Path -LiteralPath $VaultRoot -PathType Container)) { Stop-Refused "vault root is not a folder: $VaultRoot" }
$root = [System.IO.Path]::GetFullPath($VaultRoot).TrimEnd('\', '/')

# -File binds a comma list as ONE string, so it is split here.
$nodeFolders = @($NodeFolder -split ',' | ForEach-Object { ConvertTo-VaultRel $_ } | Where-Object { $_ -ne '' })
foreach ($nf in $nodeFolders) {
    if ([System.IO.Path]::IsPathRooted($nf) -or ($nf -split '/') -contains '..') { Stop-Refused "node folder is not vault-relative: $nf" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $nf) -PathType Container)) { Stop-Refused "node folder does not exist in the vault: $nf" }
}

# Every file under the vault: the .md notes are read, every file can be a target. Dot-folders
# (.obsidian, .git, .trash) and reparse points (a junction could lead outside the vault) are pruned
# at the folder, so their contents are never walked.
$fileList = New-Object System.Collections.Generic.List[object]
$pending = New-Object System.Collections.Generic.Stack[string]
$pending.Push($root)
while ($pending.Count -gt 0) {
    $dir = $pending.Pop()
    foreach ($item in @(Get-ChildItem -LiteralPath $dir -Force)) {
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
        if ($item.PSIsContainer) {
            if (-not $item.Name.StartsWith('.')) { $pending.Push($item.FullName) }
            continue
        }
        $rel = $item.FullName.Substring($root.Length + 1) -replace '\\', '/'
        $fileList.Add([pscustomobject]@{ Full = $item.FullName; Rel = $rel; Lower = $rel.ToLowerInvariant() })
    }
}
$allFiles = @($fileList | Sort-Object Lower)

# One index over every path suffix of every file, built once: '[[Name]]', '[[x/Name]]' and the full
# path all resolve in one lookup. Where two files share a suffix the shortest path wins, as the vault
# itself resolves an ambiguous name, so the result never depends on the order files were found in.
$suffixIndex = @{}
foreach ($f in $allFiles) {
    $parts = @($f.Lower -split '/')
    for ($i = 0; $i -lt $parts.Count; $i++) {
        $key = $parts[$i..($parts.Count - 1)] -join '/'
        $keys = @($key)
        if ($key.EndsWith('.md')) { $keys += $key.Substring(0, $key.Length - 3) }
        foreach ($k in $keys) {
            if (-not $suffixIndex.ContainsKey($k) -or $f.Rel.Length -lt $suffixIndex[$k].Length) { $suffixIndex[$k] = $f.Rel }
        }
    }
}
$notes = @($allFiles | Where-Object { $_.Lower.EndsWith('.md') })

function Resolve-Target {
    # Returns the vault-relative path the link points at, or $null when nothing answers it. A target
    # is resolved at its exact vault-relative path first, then at any path ending in it.
    # The exact path is always the shortest file carrying that suffix, so one lookup covers both.
    param([string]$Target)
    $t = (ConvertTo-VaultRel $Target).ToLowerInvariant()
    if ($t -eq '') { return $null }
    return $suffixIndex[$t]
}
$resolved = @{}
function Get-Resolved {
    param([string]$Target)
    if (-not $resolved.ContainsKey($Target)) { $resolved[$Target] = Resolve-Target $Target }
    return $resolved[$Target]
}

# A target ends at ']', '|', '#' or '^'; a table-escaped '\|' leaves a trailing backslash, stripped below.
$linkRx = New-Object System.Text.RegularExpressions.Regex('\[\[([^\]\|#\^]*)(?:[#\^][^\]\|]*)?(?:\|[^\]]*)?\]\]')
function Get-LinkTarget {
    param($Match)
    return $Match.Groups[1].Value.TrimEnd('\')
}

function Format-Safe {
    # Vault text is data: control characters (a terminal escape, a stray newline) never reach the output.
    param([string]$Text)
    return ($Text -replace '[\x00-\x1F\x7F]', '?')
}

function Split-Note {
    # The frontmatter lines (between a leading '---' and the next) and the body after them.
    param([string]$Text)
    $lines = @($Text -split "`r?`n")
    if ($lines.Count -ge 2 -and $lines[0].Trim() -eq '---') {
        for ($i = 1; $i -lt $lines.Count; $i++) {
            if ($lines[$i].Trim() -ne '---') { continue }
            $front = if ($i -gt 1) { @($lines[1..($i - 1)]) } else { @() }
            $body = if ($i + 1 -lt $lines.Count) { $lines[($i + 1)..($lines.Count - 1)] -join "`n" } else { '' }
            return @{ Front = $front; Body = $body }
        }
    }
    return @{ Front = @(); Body = $Text }
}

function Get-PropertyLinks {
    # Every [[...]] target under one top-level frontmatter key: its own line and the indented or list
    # lines below it.
    param([string[]]$Lines, [string]$Key)
    $keyRx = '^["'']?' + [regex]::Escape($Key) + '["'']?\s*:(.*)$'
    $targets = @()
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch $keyRx) { continue }
        $block = @($Matches[1])
        for ($j = $i + 1; $j -lt $Lines.Count; $j++) {
            if ($Lines[$j] -match '^\S' -and $Lines[$j] -notmatch '^-') { break }
            $block += $Lines[$j]
        }
        foreach ($m in $linkRx.Matches(($block -join "`n"))) { $targets += Get-LinkTarget $m }
    }
    return , $targets
}

function Test-IsNode {
    param($File)
    if ((Split-Path -Leaf $File.Rel) -ieq '_rules.md') { return $false }
    if ($nodeFolders.Count -eq 0) { return $true }
    # A database's folder note (<folder>/<folder>.md, directly in ANY named node folder, so the order of
    # overlapping folders does not matter) is its page, not a row (#4818); a branch's folder note deeper
    # down (Body/Body.md) stays a node.
    foreach ($nf in $nodeFolders) {
        $l = $nf.ToLowerInvariant()
        if ($File.Lower -eq ($l + '/' + (Split-Path -Leaf $l) + '.md')) { return $false }
    }
    foreach ($nf in $nodeFolders) { if ($File.Lower.StartsWith($nf.ToLowerInvariant() + '/')) { return $true } }
    return $false
}

function Format-Node {
    param([string]$Rel)
    if ($Rel.ToLowerInvariant().EndsWith('.md')) { return $Rel.Substring(0, $Rel.Length - 3) }
    return $Rel
}

$dead = New-Object System.Collections.Generic.List[object]
$hasStrong = @{}
$strongCount = 0
$weakCount = 0
# A fenced code block is a sample, not a link: the body scan skips it.
$fenceRx = New-Object System.Text.RegularExpressions.Regex('(?ms)^\s*(```|~~~).*?^\s*\1[^\r\n]*$')
foreach ($n in $notes) {
    $note = Split-Note ([System.IO.File]::ReadAllText($n.Full))
    $checked = @{}
    foreach ($prop in @(@{ Key = $StrongProperty; Strong = $true }, @{ Key = $WeakProperty; Strong = $false })) {
        foreach ($t in (Get-PropertyLinks $note.Front $prop.Key)) {
            if ($prop.Strong) { $strongCount++ } else { $weakCount++ }
            $checked[$t] = $true
            $hit = Get-Resolved $t
            if ($null -eq $hit) {
                $dead.Add([pscustomobject]@{ From = $n.Rel; Target = $t; Where = $prop.Key })
                continue
            }
            if ($prop.Strong -and $hit -ne $n.Rel -and $hit.ToLowerInvariant().EndsWith('.md')) {
                $hasStrong[$n.Rel] = $true
                $hasStrong[$hit] = $true
            }
        }
    }
    if ($AllLinks) {
        foreach ($m in $linkRx.Matches($fenceRx.Replace($note.Body, ''))) {
            $t = Get-LinkTarget $m
            if ($checked.ContainsKey($t)) { continue }
            $checked[$t] = $true
            if ($null -eq (Get-Resolved $t)) { $dead.Add([pscustomobject]@{ From = $n.Rel; Target = $t; Where = 'body' }) }
        }
    }
}

$nodes = @($notes | Where-Object { Test-IsNode $_ })
$orphans = @($nodes | Where-Object { -not $hasStrong.ContainsKey($_.Rel) } | ForEach-Object { $_.Rel } | Sort-Object)

$scope = if ($nodeFolders.Count -gt 0) { $nodeFolders -join ', ' } else { 'the whole vault' }
Write-Host 'vault-check: read-only (nothing is changed)'
Write-Host "  $($notes.Count) note(s) read, $($nodes.Count) node(s) under $scope, $strongCount strong and $weakCount weak link(s)"
foreach ($d in ($dead | Sort-Object From, Target)) {
    Write-Host "dead: $(Format-Safe (Format-Node $d.From)) -> [[$(Format-Safe $d.Target)]] ($(Format-Safe $d.Where))"
}
foreach ($o in $orphans) { Write-Host "orphan: $(Format-Safe (Format-Node $o))" }
Write-Host "summary: $($dead.Count) dead link(s), $($orphans.Count) orphan(s)"
exit 0
