<#
.SYNOPSIS
    Lists the dead wikilinks and the orphan nodes in a markdown vault, read-only (#4773).

.DESCRIPTION
    Onyx (04-04) has no shell, so the orphan and dead-link check his manual describes (#4583) never
    ran on a vault store. His deliverable names the check as owed and the main thread runs this one
    script, as it runs vault-move on Ian's.

    What it reads:
      - Every .md file under the vault root, skipping folders whose name starts with a dot
        (.obsidian, .trash). The frontmatter is the block between a leading '---' line and the next.
      - The strong and the weak link property in each file's frontmatter (-StrongProperty,
        -WeakProperty). A property holds wikilinks inline ("[[a|A]]", ["[[a]]", "[[b]]"]) or as a
        list on the lines below it; every [[...]] in that block counts.

    What it reports:
      - dead: a wikilink whose target file does not exist. Checked in both link properties, and with
        -AllLinks in the whole file. A target resolves when the vault holds it at that vault-relative
        path (with or without .md), or, as the vault itself resolves links, at any path ending in it
        (a bare name [[Name]] included). An embed or attachment link resolves against any file.
      - orphan: a node with no live strong link, in or out. A node is a .md file under one of the
        -NodeFolder folders (the whole vault when none is named), never a database's _rules.md. A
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

# Every file under the vault, skipping dot-folders: the .md notes are read, every file can be a target.
$allFiles = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length + 1) -replace '\\', '/'
        $dirs = @($rel -split '/')
        if ($dirs.Count -gt 1 -and @($dirs[0..($dirs.Count - 2)] | Where-Object { $_.StartsWith('.') }).Count -gt 0) { return }
        [pscustomobject]@{ Full = $_.FullName; Rel = $rel; Lower = $rel.ToLowerInvariant() }
    })
$exact = @{}
foreach ($f in $allFiles) { $exact[$f.Lower] = $f.Rel }
$notes = @($allFiles | Where-Object { $_.Lower.EndsWith('.md') })

function Resolve-Target {
    # Returns the vault-relative path the link points at, or $null when nothing answers it.
    param([string]$Target)
    $t = ConvertTo-VaultRel $Target
    if ($t -eq '') { return $null }
    $lower = $t.ToLowerInvariant()
    $candidates = @("$lower.md", $lower)
    foreach ($c in $candidates) { if ($exact.ContainsKey($c)) { return $exact[$c] } }
    foreach ($c in $candidates) {
        foreach ($f in $allFiles) { if ($f.Lower.EndsWith("/$c")) { return $f.Rel } }
    }
    return $null
}

$linkRx = New-Object System.Text.RegularExpressions.Regex('\[\[([^\]\|#\^]*)(?:[#\^][^\]\|]*)?(?:\|[^\]]*)?\]\]')

function Get-Frontmatter {
    param([string]$Text)
    $lines = @($Text -split "`r?`n")
    if ($lines.Count -lt 2 -or $lines[0].Trim() -ne '---') { return @() }
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { return @($lines[1..$i] | Select-Object -First ($i - 1)) }
    }
    return @()
}

function Get-PropertyLinks {
    # Every [[...]] target under one frontmatter key: its own line and the indented or list lines below.
    param([string[]]$Lines, [string]$Key)
    $keyRx = '^\s*["'']?' + [regex]::Escape($Key) + '["'']?\s*:(.*)$'
    $targets = @()
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch $keyRx) { continue }
        $block = @($Matches[1])
        for ($j = $i + 1; $j -lt $Lines.Count; $j++) {
            if ($Lines[$j] -match '^\S' -and $Lines[$j] -notmatch '^-') { break }
            $block += $Lines[$j]
        }
        foreach ($m in $linkRx.Matches(($block -join "`n"))) { $targets += $m.Groups[1].Value }
    }
    return , $targets
}

function Test-IsNode {
    param($File)
    if ((Split-Path -Leaf $File.Rel) -ieq '_rules.md') { return $false }
    if ($nodeFolders.Count -eq 0) { return $true }
    foreach ($nf in $nodeFolders) { if ($File.Lower.StartsWith($nf.ToLowerInvariant() + '/')) { return $true } }
    return $false
}

function Format-Node {
    param([string]$Rel)
    if ($Rel.ToLowerInvariant().EndsWith('.md')) { return $Rel.Substring(0, $Rel.Length - 3) }
    return $Rel
}

$dead = @()
$hasStrong = @{}
$strongCount = 0
$weakCount = 0
foreach ($n in $notes) {
    $text = [System.IO.File]::ReadAllText($n.Full)
    $fm = Get-Frontmatter $text
    $checked = @{}
    foreach ($prop in @(@{ Key = $StrongProperty; Strong = $true }, @{ Key = $WeakProperty; Strong = $false })) {
        foreach ($t in (Get-PropertyLinks $fm $prop.Key)) {
            if ($prop.Strong) { $strongCount++ } else { $weakCount++ }
            $checked[$t] = $true
            $hit = Resolve-Target $t
            if ($null -eq $hit) {
                $dead += [pscustomobject]@{ From = $n.Rel; Target = $t; Where = $prop.Key }
                continue
            }
            if ($prop.Strong -and $hit -ne $n.Rel -and $hit.ToLowerInvariant().EndsWith('.md')) {
                $hasStrong[$n.Rel] = $true
                $hasStrong[$hit] = $true
            }
        }
    }
    if ($AllLinks) {
        foreach ($m in $linkRx.Matches($text)) {
            $t = $m.Groups[1].Value
            if ($checked.ContainsKey($t)) { continue }
            $checked[$t] = $true
            if ($null -eq (Resolve-Target $t)) { $dead += [pscustomobject]@{ From = $n.Rel; Target = $t; Where = 'body' } }
        }
    }
}

$nodes = @($notes | Where-Object { Test-IsNode $_ })
$orphans = @($nodes | Where-Object { -not $hasStrong.ContainsKey($_.Rel) } | ForEach-Object { $_.Rel } | Sort-Object)

$scope = if ($nodeFolders.Count -gt 0) { $nodeFolders -join ', ' } else { 'the whole vault' }
Write-Host 'vault-check: read-only (nothing is changed)'
Write-Host "  $($notes.Count) note(s) read, $($nodes.Count) node(s) under $scope, $strongCount strong and $weakCount weak link(s)"
foreach ($d in ($dead | Sort-Object From, Target)) {
    Write-Host "dead: $(Format-Node $d.From) -> [[$($d.Target)]] ($($d.Where))"
}
foreach ($o in $orphans) { Write-Host "orphan: $(Format-Node $o)" }
Write-Host "summary: $($dead.Count) dead link(s), $($orphans.Count) orphan(s)"
exit 0
