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
        note in the vault. A link from a note to itself does not count. With -SeeAlsoFolder (#5324),
        a node under that folder has no strong property: its strong links are the wikilinks in its
        body under the -SeeAlsoHeading heading, and those count here, in or out, the same way.

      - The See-also section (#5324), only with -SeeAlsoFolder. A page in a chapter layer carries no link
        properties; its links to other chapters are wikilinks in the body under a heading (-SeeAlsoHeading,
        'See also' by default, any level). The section runs until the next heading of the same or a
        higher level; fenced code is skipped. For a note under a -SeeAlsoFolder folder these links
        stand in for the -StrongProperty ones: they are checked for a dead target (reported as
        '(<heading>)') and count for the orphan check. The weak property is read as everywhere else.
        Notes outside those folders are judged by their properties exactly as before.

      - The body links (#5392), only with -BodyLinkFolder. A page in a life hub's chapter layer has no
        See-also section either: its links stand in its prose. For a note under such a folder every
        wikilink in the body stands in for the -StrongProperty ones, outside code and %% comments %% and
        outside the log trail (-LogHeading), whose links name logs. A dead target is reported as '(body)'.
        A folder named in both parameters is read this way.

      - endpoint-view / endpoint-snippet-missing / endpoint-snippet-stale / endpoint-snippet-mixed (#4955, #5430), only with
        -FlatRoot, for a hub that declares the flat, question-driven shape. An endpoint folder is a
        folder under a flat root with no subfolder of its own: its decision question is None, so it
        has no answers. endpoint-view: its folder note (<folder>/<folder>.md) is missing or embeds no
        view named after the folder from a .base file (![[<x>.base#<folder>]]). With
        -EndpointSnippet, the CSS snippet that collapses endpoints in the file explorer is read for
        its data-path="..." values: endpoint-snippet-missing names an endpoint not among them,
        endpoint-snippet-stale a listed path that is no endpoint folder (any more). Paths compare
        exactly, case included, as a CSS attribute selector does. Sibling folders either all expand
        or all stay collapsed (#5430), so a mixed sibling group (an endpoint beside a non-endpoint,
        same parent, the parent not the vault root) is judged as a whole: its members are never
        missing or stale, and endpoint-snippet-mixed names the parent folder when the group is
        partly listed. Among the vault root's own child folders a mix is allowed and the plain
        missing/stale rules apply.

      - logbook-no-subject / logbook-about-not-note / logbook-retired / logbook-issue-outside /
        logbook-issue-in-body (#4980, #4989), only with -LogbookFolder. Every .md under a logbook
        folder (recursively, never a dot-folder, a _rules.md or the folder's own folder note) is a
        Logbook note, and it names its subject in ONE property, -AboutProperty ('About', #4986). Any
        other property, a weak link or a link in the body is no subject.
        logbook-no-subject: About is missing or holds no wikilink.
        logbook-about-not-note: an About link that is no note: dead, a folder note
        (<folder>/<folder>.md), a .base, a _rules.md, or any other non-.md file.
        logbook-retired: the note still carries a retired subject property (-RetiredProperty,
        'Dossier,Issue,Person' by default) as a frontmatter key, empty or not.
        With -IssuesFolder: logbook-issue-outside: an About link that points into the issues folder
        (by its resolved path, or by its own text where it is dead) is not a note there (a .base or
        the store's folder note is outside, it must be an issue note); logbook-issue-in-body: a note
        reported as no-subject links a note under the issues folder in its body (outside fenced
        code), so the link is there but in the wrong place.

      - folder-note-class-missing (#5229), only with -FolderNoteClass. Every folder note in the vault
        (<folder>/<folder>.md, never under a dot-folder) whose cssclasses property does not hold that
        class: the hub's CSS snippet hides the property list on a folder note through it (#5216), so
        one created without it shows the list again. cssclasses is read inline ("x", [x, y]) or as a
        list on the lines below it; the class compares case-insensitively.

    Writes nothing. Exit 0 when the vault was read, whatever it found; exit 1 on a refusal (a vault
    root that is not an absolute folder, a node, flat-root, logbook or issues folder that is not in
    it, a snippet that is not a file in it, or a snippet without a flat root).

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

.PARAMETER SeeAlsoFolder
    Vault-relative folder(s) whose notes carry their strong links as wikilinks under a heading in the
    body instead of in -StrongProperty, comma-separated (#5324): a life hub's chapter layer, the
    owner's own folder named in the hub's settings. Empty (the default) leaves every note judged by
    its properties.

.PARAMETER SeeAlsoHeading
    The heading whose section holds those links, any heading level, compared case-insensitively.
    Default 'See also'; a Dutch hub passes 'Zie ook'. Needs -SeeAlsoFolder to have an effect.

.PARAMETER BodyLinkFolder
    Vault-relative folder(s) whose notes carry their strong links anywhere in the body, comma-separated
    (#5392): a life hub's chapter layer, where a link stands in the sentence it belongs to. Empty by default.

.PARAMETER LogHeading
    The log-trail heading(s) whose section -BodyLinkFolder leaves out, comma-separated, any level, any
    case. 'Log,Logbook,Bewerkingsgeschiedenis' by default (#5308).

.PARAMETER FlatRoot
    Vault-relative root folder(s) of the flat, question-driven shape, comma-separated. Pass it only
    where the hub's settings declare 'hub shape: flat'; it turns on the endpoint-folder checks.

.PARAMETER EndpointSnippet
    Vault-relative path of the CSS snippet that collapses the endpoint folders (the hub's settings
    name it as 'endpoint snippet', for example .obsidian/snippets/endpoints.css). Needs -FlatRoot.

.PARAMETER LogbookFolder
    Vault-relative folder(s) of the Logbook (the updates store), comma-separated. Turns on the
    logbook checks; without it none of them runs.

.PARAMETER AboutProperty
    The one property that holds a Logbook note's subject (#4986). Default 'About'; a hub whose schema
    names it otherwise passes that name.

.PARAMETER RetiredProperty
    The subject properties About replaced on a Logbook note, comma-separated; each one still present
    is reported. Default 'Dossier,Issue,Person'.

.PARAMETER IssuesFolder
    Vault-relative folder of the Issues store. With -LogbookFolder, an About link into it must resolve
    to a note there, and a subject-less note linking one in its body is named.

.PARAMETER FolderNoteClass
    The cssclasses value every folder note must carry, 'folder-note' where the hub's CSS snippet uses
    it (#5216). Turns on the folder-note-class check; empty (the default) leaves it off, so a hub that
    does not use the class is not flooded.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File check-links.ps1 -VaultRoot 'D:\Vault' -NodeFolder 'Brein/Dossiers,Brein/Notities'
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$VaultRoot,
    [string]$NodeFolder = '',
    [string]$StrongProperty = 'Sterke links',
    [string]$WeakProperty = 'Zwakke links',
    [switch]$AllLinks,
    [string]$FlatRoot = '',
    [string]$EndpointSnippet = '',
    [string]$LogbookFolder = '',
    [string]$AboutProperty = 'About',
    [string]$RetiredProperty = 'Dossier,Issue,Person',
    [string]$IssuesFolder = '',
    [string]$FolderNoteClass = '',
    [string]$SeeAlsoFolder = '',
    [string]$SeeAlsoHeading = 'See also',
    [string]$BodyLinkFolder = '',
    [string]$LogHeading = 'Log,Logbook,Bewerkingsgeschiedenis'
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
$flatRoots = @($FlatRoot -split ',' | ForEach-Object { ConvertTo-VaultRel $_ } | Where-Object { $_ -ne '' })
foreach ($fr in $flatRoots) {
    if ([System.IO.Path]::IsPathRooted($fr) -or ($fr -split '/') -contains '..') { Stop-Refused "flat root is not vault-relative: $fr" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $fr) -PathType Container)) { Stop-Refused "flat root does not exist in the vault: $fr" }
}
$logbookFolders = @($LogbookFolder -split ',' | ForEach-Object { ConvertTo-VaultRel $_ } | Where-Object { $_ -ne '' })
foreach ($lf in $logbookFolders) {
    if ([System.IO.Path]::IsPathRooted($lf) -or ($lf -split '/') -contains '..') { Stop-Refused "logbook folder is not vault-relative: $lf" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $lf) -PathType Container)) { Stop-Refused "logbook folder does not exist in the vault: $lf" }
}
$seeAlsoFolders = @($SeeAlsoFolder -split ',' | ForEach-Object { ConvertTo-VaultRel $_ } | Where-Object { $_ -ne '' })
foreach ($sf in $seeAlsoFolders) {
    if ([System.IO.Path]::IsPathRooted($sf) -or ($sf -split '/') -contains '..') { Stop-Refused "see-also folder is not vault-relative: $sf" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $sf) -PathType Container)) { Stop-Refused "see-also folder does not exist in the vault: $sf" }
}
$seeHeading = $SeeAlsoHeading.Trim()
if ($seeAlsoFolders.Count -gt 0 -and $seeHeading -eq '') { Stop-Refused '-SeeAlsoHeading is empty: the See-also links sit under a named heading' }
$bodyLinkFolders = @($BodyLinkFolder -split ',' | ForEach-Object { ConvertTo-VaultRel $_ } | Where-Object { $_ -ne '' })
foreach ($bf in $bodyLinkFolders) {
    if ([System.IO.Path]::IsPathRooted($bf) -or ($bf -split '/') -contains '..') { Stop-Refused "body-link folder is not vault-relative: $bf" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $bf) -PathType Container)) { Stop-Refused "body-link folder does not exist in the vault: $bf" }
}
$logHeadings = @($LogHeading -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
$issuesRel = ConvertTo-VaultRel $IssuesFolder
if ($issuesRel -ne '') {
    if ([System.IO.Path]::IsPathRooted($issuesRel) -or ($issuesRel -split '/') -contains '..') { Stop-Refused "issues folder is not vault-relative: $issuesRel" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $issuesRel) -PathType Container)) { Stop-Refused "issues folder does not exist in the vault: $issuesRel" }
}
$aboutKey = $AboutProperty.Trim()
if ($aboutKey -eq '') { Stop-Refused '-AboutProperty is empty: a Logbook note names its subject in one property' }
$retiredProps = @($RetiredProperty -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' -and $_ -ne $aboutKey })
$snippetRel = ConvertTo-VaultRel $EndpointSnippet
if ($snippetRel -ne '') {
    if ($flatRoots.Count -eq 0) { Stop-Refused "-EndpointSnippet needs -FlatRoot: the snippet is checked against the flat root's endpoint folders" }
    if ([System.IO.Path]::IsPathRooted($snippetRel) -or ($snippetRel -split '/') -contains '..') { Stop-Refused "endpoint snippet is not vault-relative: $snippetRel" }
    if (-not (Test-Path -LiteralPath (Join-Path $root $snippetRel) -PathType Leaf)) { Stop-Refused "endpoint snippet is not a file in the vault: $snippetRel" }
}

# Every file under the vault: the .md notes are read, every file can be a target. Dot-folders
# (.obsidian, .git, .trash) and reparse points (a junction could lead outside the vault) are pruned
# at the folder, so their contents are never walked.
$fileList = New-Object System.Collections.Generic.List[object]
# Every walked folder (vault-relative) -> whether it holds a walked subfolder; the endpoint check reads it.
$hasSubfolder = @{}
$pending = New-Object System.Collections.Generic.Stack[string]
$pending.Push($root)
while ($pending.Count -gt 0) {
    $dir = $pending.Pop()
    $dirRel = if ($dir.Length -gt $root.Length) { $dir.Substring($root.Length + 1) -replace '\\', '/' } else { '' }
    $hasSubfolder[$dirRel] = $false
    foreach ($item in @(Get-ChildItem -LiteralPath $dir -Force)) {
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { continue }
        if ($item.PSIsContainer) {
            if (-not $item.Name.StartsWith('.')) { $pending.Push($item.FullName); $hasSubfolder[$dirRel] = $true }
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

function Get-SectionLinks {
    # Every [[...]] target in the body section under a heading named $Heading (any level): the section
    # runs until the next heading of the same or a higher level. Fenced code is skipped first, so a
    # '#' line in a sample is no heading.
    param([string]$Body, [string]$Heading)
    $targets = @()
    $level = 0
    foreach ($line in @($fenceRx.Replace($Body, '') -split "`r?`n")) {
        if ($line -match '^ {0,3}(#{1,6})\s+(.*?)\s*#*\s*$') {
            $l = $Matches[1].Length
            if ($level -gt 0 -and $l -le $level) { $level = 0 }
            if ($level -eq 0 -and $Matches[2].Trim() -ieq $Heading) { $level = $l }
            continue
        }
        if ($level -eq 0) { continue }
        foreach ($m in $linkRx.Matches($line)) { $targets += Get-LinkTarget $m }
    }
    return , $targets
}

function Get-BodyLinks {
    # Every [[...]] target in the body, outside fenced code, inline code and %% comments %%, none of
    # which the vault renders as a link. A link to a heading of the same note
    # ([[#Part]], as in a table of contents) names no file, so it is no target. A section under one of
    # the $SkipHeading names is left out, until the next heading of the same or a higher level.
    param([string]$Body, [string[]]$SkipHeading = @())
    $targets = @()
    $level = 0
    $text = $fenceRx.Replace($Body, '')
    $text = [regex]::Replace($text, '(?<!`)(`+)(?!`)[^\r\n]*?(?<!`)\1(?!`)', '')
    $text = [regex]::Replace($text, '(?s)%%.*?%%', '')
    foreach ($line in @($text -split "`r?`n")) {
        if ($line -match '^ {0,3}(#{1,6})\s+(.*?)\s*#*\s*$') {
            $l = $Matches[1].Length
            if ($level -gt 0 -and $l -le $level) { $level = 0 }
            if ($level -eq 0 -and $SkipHeading -icontains $Matches[2].Trim()) { $level = $l }
        }
        if ($level -gt 0) { continue }
        foreach ($m in $linkRx.Matches($line)) {
            $t = Get-LinkTarget $m
            if ($t.Trim() -ne '') { $targets += $t }
        }
    }
    return , $targets
}

function Test-InFolder {
    param($File, [string[]]$Folders)
    foreach ($sf in $Folders) { if ($File.Lower.StartsWith($sf.ToLowerInvariant() + '/')) { return $true } }
    return $false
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
    $inBodyLinks = Test-InFolder $n $bodyLinkFolders
    $inSeeAlso = (-not $inBodyLinks) -and (Test-InFolder $n $seeAlsoFolders)
    foreach ($prop in @(@{ Key = $StrongProperty; Strong = $true }, @{ Key = $WeakProperty; Strong = $false })) {
        $fromSection = $prop.Strong -and $inSeeAlso
        $fromBody = $prop.Strong -and $inBodyLinks
        $propLinks = if ($fromBody) { Get-BodyLinks $note.Body $logHeadings } elseif ($fromSection) { Get-SectionLinks $note.Body $seeHeading } else { Get-PropertyLinks $note.Front $prop.Key }
        $propLabel = if ($fromBody) { 'body' } elseif ($fromSection) { $seeHeading } else { $prop.Key }
        foreach ($t in $propLinks) {
            if ($prop.Strong) { $strongCount++ } else { $weakCount++ }
            $checked[$t] = $true
            $hit = Get-Resolved $t
            if ($null -eq $hit) {
                $dead.Add([pscustomobject]@{ From = $n.Rel; Target = $t; Where = $propLabel })
                continue
            }
            if ($prop.Strong -and $hit -ne $n.Rel -and $hit.ToLowerInvariant().EndsWith('.md')) {
                $hasStrong[$n.Rel] = $true
                $hasStrong[$hit] = $true
            }
        }
    }
    if ($AllLinks) {
        foreach ($t in (Get-BodyLinks $note.Body)) {
            if ($checked.ContainsKey($t)) { continue }
            $checked[$t] = $true
            if ($null -eq (Get-Resolved $t)) { $dead.Add([pscustomobject]@{ From = $n.Rel; Target = $t; Where = 'body' }) }
        }
    }
}

$nodes = @($notes | Where-Object { Test-IsNode $_ })
$orphans = @($nodes | Where-Object { -not $hasStrong.ContainsKey($_.Rel) } | ForEach-Object { $_.Rel } | Sort-Object)

# The endpoint folders of a flat hub (#4955): a folder under a flat root with no subfolder of its own.
$endpointNoView = @()
$snippetMissing = @()
$snippetStale = @()
$snippetMixed = @()
$endpoints = @()
if ($flatRoots.Count -gt 0) {
    $endpoints = @($hasSubfolder.Keys | Where-Object {
            $k = $_
            (-not $hasSubfolder[$k]) -and @($flatRoots | Where-Object { $k -eq $_ -or $k.StartsWith($_ + '/') }).Count -gt 0
        } | Sort-Object)
    $embedRx = New-Object System.Text.RegularExpressions.Regex('!\[\[([^\]\|#\^]*)#([^\]\|]*)(?:\|[^\]]*)?\]\]')
    $byRel = @{}
    foreach ($n in $notes) { $byRel[$n.Rel] = $n }
    foreach ($ep in $endpoints) {
        $leaf = Split-Path -Leaf $ep
        $folderNote = "$ep/$leaf.md"
        $hasView = $false
        if ($byRel.ContainsKey($folderNote)) {
            $body = (Split-Note ([System.IO.File]::ReadAllText($byRel[$folderNote].Full))).Body
            foreach ($m in $embedRx.Matches($fenceRx.Replace($body, ''))) {
                $hit = Get-Resolved $m.Groups[1].Value
                if ($null -ne $hit -and $hit.ToLowerInvariant().EndsWith('.base') -and $m.Groups[2].Value.Trim() -ieq $leaf) { $hasView = $true; break }
            }
        }
        if (-not $hasView) { $endpointNoView += $ep }
    }
    if ($snippetRel -ne '') {
        # A commented-out selector collapses nothing, so CSS comments are dropped first. -CaseSensitive:
        # 'Mine/Log' and 'Mine/log' are two selectors, and only one of them can match the folder.
        $css = [regex]::Replace([System.IO.File]::ReadAllText((Join-Path $root $snippetRel)), '(?s)/\*.*?\*/', '')
        $listed = @([regex]::Matches($css, 'data-path\s*=\s*["'']([^"'']*)["'']') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique -CaseSensitive)
        # Sibling folders either all expand or all stay collapsed (#5430), so a mixed group (an endpoint
        # beside a non-endpoint, same parent, parent not the vault root) is judged as a whole.
        $inMixed = New-Object System.Collections.Generic.HashSet[string]
        $groups = @{}
        foreach ($k in $hasSubfolder.Keys) {
            $slash = $k.LastIndexOf('/')
            if ($slash -lt 0) { continue }
            $parent = $k.Substring(0, $slash)
            if (-not $groups.ContainsKey($parent)) { $groups[$parent] = New-Object System.Collections.Generic.List[string] }
            $groups[$parent].Add($k)
        }
        foreach ($parent in ($groups.Keys | Sort-Object)) {
            $members = @($groups[$parent])
            $nEnd = @($members | Where-Object { $endpoints -ccontains $_ }).Count
            if ($nEnd -eq 0 -or $nEnd -eq $members.Count) { continue }
            foreach ($m in $members) { [void]$inMixed.Add($m) }
            $nListed = @($members | Where-Object { $listed -ccontains $_ }).Count
            if ($nListed -ne 0 -and $nListed -ne $members.Count) { $snippetMixed += $parent }
        }
        $snippetMissing = @($endpoints | Where-Object { ($listed -cnotcontains $_) -and -not $inMixed.Contains($_) })
        $snippetStale = @($listed | Where-Object { ($endpoints -cnotcontains $_) -and -not $inMixed.Contains($_) })
        $snippetMixed = @($snippetMixed | Sort-Object)
    }
}

# The Logbook (#4980, #4989): every note under a logbook folder names its subject in About (#4986).
function Test-HasProperty {
    # Whether a top-level frontmatter key is present, whatever its value (an empty one included).
    param([string[]]$Lines, [string]$Key)
    $keyRx = '^["'']?' + [regex]::Escape($Key) + '["'']?\s*:'
    foreach ($l in $Lines) { if ($l -match $keyRx) { return $true } }
    return $false
}
function Test-IsFolderNote {
    # <folder>/<folder>.md: a folder's page, never a row of it.
    param([string]$Rel)
    $parent = Split-Path -Parent $Rel
    if ([string]::IsNullOrEmpty($parent)) { return $false }
    return ([System.IO.Path]::GetFileNameWithoutExtension($Rel) -ieq (Split-Path -Leaf $parent))
}
function Get-NotNoteReason {
    # Why a resolved About target is no note, or $null when it is one.
    param([string]$Hit)
    if ($null -eq $Hit -or $Hit -eq '') { return 'dead' }
    $lower = $Hit.ToLowerInvariant()
    if ($lower.EndsWith('.base')) { return '.base' }
    if (-not $lower.EndsWith('.md')) { return 'no note' }
    if ((Split-Path -Leaf $lower) -eq '_rules.md') { return '_rules.md' }
    if (Test-IsFolderNote $Hit) { return 'folder note' }
    return $null
}
$logNoSubject = @()
$logAboutNotNote = New-Object System.Collections.Generic.List[object]
$logRetired = New-Object System.Collections.Generic.List[object]
$logIssueOutside = New-Object System.Collections.Generic.List[object]
$logIssueInBody = New-Object System.Collections.Generic.List[object]
$logCount = 0
if ($logbookFolders.Count -gt 0) {
    $issuesLower = $issuesRel.ToLowerInvariant()
    $isIssueNote = { param($Hit) ($null -ne $Hit) -and $Hit.ToLowerInvariant().StartsWith($issuesLower + '/') -and $Hit.ToLowerInvariant().EndsWith('.md') -and -not (Test-IsFolderNote $Hit) }
    $logNotes = @($notes | Where-Object {
            $f = $_
            if ((Split-Path -Leaf $f.Rel) -ieq '_rules.md') { return $false }
            foreach ($lf in $logbookFolders) {
                $l = $lf.ToLowerInvariant()
                if ($f.Lower -eq ($l + '/' + (Split-Path -Leaf $l) + '.md')) { return $false }
            }
            foreach ($lf in $logbookFolders) { if ($f.Lower.StartsWith($lf.ToLowerInvariant() + '/')) { return $true } }
            return $false
        })
    $logCount = $logNotes.Count
    $noSubject = New-Object System.Collections.Generic.List[string]
    foreach ($n in $logNotes) {
        $note = Split-Note ([System.IO.File]::ReadAllText($n.Full))
        $aboutLinks = @(foreach ($t in (Get-PropertyLinks $note.Front $aboutKey)) { if ($t.Trim() -ne '') { $t } })
        $hasSubject = $aboutLinks.Count -gt 0
        foreach ($t in $aboutLinks) {
            $why = Get-NotNoteReason (Get-Resolved $t)
            if ($null -ne $why) { $logAboutNotNote.Add([pscustomobject]@{ From = $n.Rel; Target = $t; Why = $why }) }
        }
        $carried = @($retiredProps | Where-Object { Test-HasProperty $note.Front $_ })
        if ($carried.Count -gt 0) { $logRetired.Add([pscustomobject]@{ From = $n.Rel; Props = ($carried -join ', ') }) }
        if (-not $hasSubject) {
            $noSubject.Add($n.Rel)
            if ($issuesRel -ne '') {
                $seen = @{}
                foreach ($m in $linkRx.Matches($fenceRx.Replace($note.Body, ''))) {
                    $t = Get-LinkTarget $m
                    if ($seen.ContainsKey($t) -or $t.Trim() -eq '') { continue }
                    $seen[$t] = $true
                    if (& $isIssueNote (Get-Resolved $t)) { $logIssueInBody.Add([pscustomobject]@{ From = $n.Rel; Target = $t }) }
                }
            }
        }
        if ($issuesRel -ne '') {
            # An About link counts as pointing into the Issues store by where it resolves, or, where it
            # is dead, by its own text; a link to a story elsewhere is no issue link and is never named.
            foreach ($t in $aboutLinks) {
                $hit = Get-Resolved $t
                $into = if ($null -ne $hit) { $hit.ToLowerInvariant().StartsWith($issuesLower + '/') } else { (ConvertTo-VaultRel $t).ToLowerInvariant().StartsWith($issuesLower + '/') }
                if ($into -and -not (& $isIssueNote $hit)) { $logIssueOutside.Add([pscustomobject]@{ From = $n.Rel; Target = $t }) }
            }
        }
    }
    $logNoSubject = @($noSubject | Sort-Object)
}

# Folder notes without the hub's folder-note class (#5229, the #5216 rule): opt-in, every folder note.
function Get-PropertyValues {
    # The plain values of one top-level frontmatter key: inline ("x", [x, y]) or as a list below it.
    param([string[]]$Lines, [string]$Key)
    $keyRx = '^["'']?' + [regex]::Escape($Key) + '["'']?\s*:(.*)$'
    $values = @()
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -notmatch $keyRx) { continue }
        $parts = @($Matches[1].Trim().Trim('[', ']') -split ',')
        for ($j = $i + 1; $j -lt $Lines.Count; $j++) {
            if ($Lines[$j] -match '^\S' -and $Lines[$j] -notmatch '^-') { break }
            $parts += ($Lines[$j].Trim() -replace '^-\s*', '')
        }
        foreach ($v in $parts) { $v = $v.Trim().Trim('"', "'").Trim(); if ($v -ne '') { $values += $v } }
    }
    return , $values
}
$folderNoteClass = $FolderNoteClass.Trim()
$folderNotes = @()
$classMissing = @()
if ($folderNoteClass -ne '') {
    $folderNotes = @($notes | Where-Object { Test-IsFolderNote $_.Rel })
    $classMissing = @($folderNotes | Where-Object {
            $classes = Get-PropertyValues (Split-Note ([System.IO.File]::ReadAllText($_.Full))).Front 'cssclasses'
            @($classes | Where-Object { $_ -ieq $folderNoteClass }).Count -eq 0
        } | ForEach-Object { $_.Rel } | Sort-Object)
}

$scope = if ($nodeFolders.Count -gt 0) { $nodeFolders -join ', ' } else { 'the whole vault' }
Write-Host 'vault-check: read-only (nothing is changed)'
Write-Host "  $($notes.Count) note(s) read, $($nodes.Count) node(s) under $scope, $strongCount strong and $weakCount weak link(s)"
foreach ($d in ($dead | Sort-Object From, Target)) {
    Write-Host "dead: $(Format-Safe (Format-Node $d.From)) -> [[$(Format-Safe $d.Target)]] ($(Format-Safe $d.Where))"
}
foreach ($o in $orphans) { Write-Host "orphan: $(Format-Safe (Format-Node $o))" }
foreach ($e in $endpointNoView) { Write-Host "endpoint-view: $(Format-Safe $e)" }
foreach ($e in $snippetMissing) { Write-Host "endpoint-snippet-missing: $(Format-Safe $e)" }
foreach ($e in $snippetStale) { Write-Host "endpoint-snippet-stale: $(Format-Safe $e)" }
foreach ($e in $snippetMixed) { Write-Host "endpoint-snippet-mixed: $(Format-Safe $e)" }
foreach ($e in $logNoSubject) { Write-Host "logbook-no-subject: $(Format-Safe (Format-Node $e))" }
foreach ($e in ($logAboutNotNote | Sort-Object From, Target)) {
    Write-Host "logbook-about-not-note: $(Format-Safe (Format-Node $e.From)) -> [[$(Format-Safe $e.Target)]] ($($e.Why))"
}
foreach ($e in ($logRetired | Sort-Object From)) {
    Write-Host "logbook-retired: $(Format-Safe (Format-Node $e.From)) ($(Format-Safe $e.Props))"
}
foreach ($e in ($logIssueOutside | Sort-Object From, Target)) {
    Write-Host "logbook-issue-outside: $(Format-Safe (Format-Node $e.From)) -> [[$(Format-Safe $e.Target)]] ($(Format-Safe $aboutKey))"
}
foreach ($e in ($logIssueInBody | Sort-Object From, Target)) {
    Write-Host "logbook-issue-in-body: $(Format-Safe (Format-Node $e.From)) -> [[$(Format-Safe $e.Target)]]"
}
foreach ($e in $classMissing) { Write-Host "folder-note-class-missing: $(Format-Safe (Format-Node $e))" }
$summary = "summary: $($dead.Count) dead link(s), $($orphans.Count) orphan(s)"
if ($flatRoots.Count -gt 0) {
    $summary += ", $($endpoints.Count) endpoint folder(s), $($endpointNoView.Count) without a view"
    if ($snippetRel -ne '') { $summary += ", $($snippetMissing.Count) missing from and $($snippetStale.Count) stale in the snippet, $($snippetMixed.Count) mixed sibling group(s)" }
}
if ($logbookFolders.Count -gt 0) { $summary += ", $logCount logbook note(s), $($logNoSubject.Count) without a subject" }
if ($folderNoteClass -ne '') { $summary += ", $($folderNotes.Count) folder note(s), $($classMissing.Count) without the class" }
Write-Host $summary
exit 0
