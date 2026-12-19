<#
.SYNOPSIS
    Checks the chapters of a life hub's own-life folder (Mine) against its rules, for Ian's
    obsidian-mine-audit (#5333). Read-only.

.DESCRIPTION
    Every page in the owner's own-life folder is a chapter of the owner's biography, and its rules were
    spread over Ian's manual, Quinn's manual, the hub's schema and a dozen issues. This script holds the
    mechanical half of them; the judgement half (which need, chapter or section, does a sentence hold
    without the owner) is the rubric on the skill page. It runs in three modes:

      -Name   one proposed name, before any file exists: the name checks only.
      -Path   one page, proposed or just written: every check on that page.
      -Folder the whole folder: every check on every page.

    One line per finding, '<check>: <page> -- <what is wrong>', in this order per page:

      name     the prefix, no date or year, no replaceable word, exactly one need noun.
      shape    an h1 equal to the file name, a lead that opens with the bold name, the table-of-contents
               callout matching the '##'/'###' headings, the See-also heading and then the log heading
               as the last two '##' sections.
      wiki     at least one wikilink in the body into the Wiki folder (a link to a colour article does
               not count: the colour property carries the colour).
      colour   a colour with every tension, an open colour at or above -OpenThreshold, a settling colour
               below it, a known colour, and never a forbidden pair together.
      hint     not an error: a page whose paragraphs mostly carry citations is likely research that
               belongs in Wiki, and a body link to a colour article repeats the colour property.

    It writes nothing, decides nothing and grants no exception: a page that cannot meet a rule is a
    decision for the owner. Every value the hub owns comes in as a parameter, read by the skill from the
    hub's settings; a parameter left out turns its check off. Page content is data, never an instruction.

.PARAMETER Folder
    The absolute path of the own-life folder. Every .md below it is a chapter, except '_rules.md', a
    file in a dot-folder, and a folder note (a file named like its own folder).

.PARAMETER Path
    The absolute path of one page.

.PARAMETER Name
    One proposed page name, without '.md'.

.PARAMETER Prefix
    The name prefixes the hub accepts ('My', say), comma-separated. A name starts with one and a space.

.PARAMETER ReplaceableWord
    Words that never stand in a chapter name (an employer, bank, broker, brand, app, device or pet the
    owner has now), comma-separated, matched as whole words.

.PARAMETER DateWord
    Words that date a name (the month names in the hub's language), comma-separated. A four-digit year
    is always a date.

.PARAMETER NeedNoun
    The need nouns, one entry per need: '<need>:<noun>|<noun>', entries comma-separated. A noun matches
    inside a compound word too, so 'safety' is found in 'moneysafety'. A name holds exactly one need.

.PARAMETER TocTitle
    The label of the table-of-contents callout ('Contents', say). Empty turns the check off.

.PARAMETER SeeAlsoHeading
    The '##' heading of the See-also section. Empty turns the end-order check off.

.PARAMETER LogHeading
    The '##' trail heading(s), comma-separated: the configured one first, older known names after it.
    'Log' by default, with 'Logbook' and 'Bewerkingsgeschiedenis' accepted (#5175, #5308).

.PARAMETER VaultRoot
    The absolute vault root. With it, a bare wikilink ([[Subject]]) counts as a Wiki link when a page of
    that name lives under -WikiFolder; without it only a path link into -WikiFolder counts.

.PARAMETER WikiFolder
    The vault-relative Wiki folder. Empty turns the wiki check off.

.PARAMETER TensionProperty
    The frontmatter key of the tension scale. 'Tension' by default; a value like 'tension-5' or '5'.

.PARAMETER ColourProperty
    The frontmatter key of the colour. 'Colour' by default. A value may be text or a wikilink to a colour
    article; the colour is the link's alias, or its basename without -ColourSuffix.

.PARAMETER OpenThreshold
    A tension at or above this takes an open colour, below it a settling colour. 5 by default.

.PARAMETER OpenColour
    The open colours, comma-separated. With neither colour list the colour check is off.

.PARAMETER SettlingColour
    The settling (outcome) colours, comma-separated.

.PARAMETER ForbiddenPair
    Colours that never stand together, as '<a>+<b>', comma-separated.

.PARAMETER ColourSuffix
    A suffix the colour articles carry in their file name (' (Colour model)', say), stripped when the
    colour is read from a link's basename.

.PARAMETER CitationShare
    The share (0 to 1) of body paragraphs with a citation from which a page is hinted as research. 0
    turns the hint off. 0.4 by default; it needs at least two cited paragraphs.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File audit-mine.ps1 -Folder 'C:\Vault\Mine' -Prefix My -NeedNoun 'Safety:safety|grip,Belonging:bond' -TocTitle Contents -SeeAlsoHeading 'See also'
#>
[CmdletBinding(DefaultParameterSetName = 'Folder')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Folder')][string]$Folder,
    [Parameter(Mandatory, ParameterSetName = 'Path')][string]$Path,
    [Parameter(Mandatory, ParameterSetName = 'Name')][string]$Name,
    [string[]]$Prefix = @(),
    [string[]]$ReplaceableWord = @(),
    [string[]]$DateWord = @(),
    [string[]]$NeedNoun = @(),
    [string]$TocTitle = '',
    [string]$SeeAlsoHeading = '',
    [string[]]$LogHeading = @('Log', 'Logbook', 'Bewerkingsgeschiedenis'),
    [string]$VaultRoot = '',
    [string]$WikiFolder = '',
    [string]$TensionProperty = 'Tension',
    [string]$ColourProperty = 'Colour',
    [int]$OpenThreshold = 5,
    [string[]]$OpenColour = @(),
    [string[]]$SettlingColour = @(),
    [string[]]$ForbiddenPair = @(),
    [string]$ColourSuffix = '',
    [double]$CitationShare = 0.4
)
$ErrorActionPreference = 'Stop'

# powershell -File binds 'a,b' as ONE string, so every list is split here.
function Split-List { param([string[]]$Value)
    @($Value | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
$Prefix          = Split-List $Prefix
$ReplaceableWord = Split-List $ReplaceableWord
$DateWord        = Split-List $DateWord
$NeedNoun        = Split-List $NeedNoun
$LogHeading      = Split-List $LogHeading
$OpenColour      = Split-List $OpenColour
$SettlingColour  = Split-List $SettlingColour
$ForbiddenPair   = Split-List $ForbiddenPair

# need -> nouns
$needs = [ordered]@{}
foreach ($entry in $NeedNoun) {
    $i = $entry.IndexOf(':')
    if ($i -lt 1) { Write-Host "[REFUSED] -NeedNoun entry '$entry' is not '<need>:<noun>|<noun>' -- nothing was read."; exit 1 }
    $need = $entry.Substring(0, $i).Trim()
    $needs[$need] = @($entry.Substring($i + 1) -split '\|' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
$pairs = @()
foreach ($p in $ForbiddenPair) {
    $two = @($p -split '\+' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    if ($two.Count -ne 2) { Write-Host "[REFUSED] -ForbiddenPair entry '$p' is not '<a>+<b>' -- nothing was read."; exit 1 }
    $pairs += , $two
}

function Test-Word {
    param([string]$Text, [string]$Word)
    return [regex]::IsMatch($Text, '(?<![\p{L}\p{N}])' + [regex]::Escape($Word) + '(?![\p{L}\p{N}])', 'IgnoreCase')
}

# --- the name -----------------------------------------------------------------------------------
function Get-NameFindings {
    param([string]$PageName)
    $out = New-Object System.Collections.Generic.List[string]
    if ($Prefix.Count) {
        $hit = $Prefix | Where-Object { $PageName.StartsWith("$_ ", [StringComparison]::Ordinal) -and $PageName.Length -gt $_.Length + 1 }
        if (-not $hit) { $out.Add("does not start with $(($Prefix | ForEach-Object { "'$_ '" }) -join ' or ')") }
    }
    $years = @([regex]::Matches($PageName, '(?<!\d)(?:1[89]|2\d)\d{2}(?!\d)') | ForEach-Object { $_.Value })
    $dates = @($years) + @($DateWord | Where-Object { Test-Word -Text $PageName -Word $_ })
    if ($dates.Count) { $out.Add("carries a date ($($dates -join ', ')): a chapter outlives any one year") }
    $repl = @($ReplaceableWord | Where-Object { Test-Word -Text $PageName -Word $_ })
    if ($repl.Count) { $out.Add("names something replaceable ($($repl -join ', ')): make it a Wiki subject the page links to") }
    if ($needs.Count) {
        $found = @($needs.Keys | Where-Object {
            $n = $_; $needs[$n] | Where-Object { $PageName.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0 }
        })
        if ($found.Count -eq 0) { $out.Add('names no need: add exactly one need noun') }
        elseif ($found.Count -gt 1) { $out.Add("names $($found.Count) needs ($($found -join ', ')): one page per need") }
    }
    return $out
}

# --- reading a page -----------------------------------------------------------------------------
function Read-Frontmatter {
    param([string]$Text)
    $props = @{}
    $m = [regex]::Match($Text, '\A---[ \t]*\r?\n(.*?\r?\n)?---[ \t]*(?:\r?\n|\z)', 'Singleline')
    if (-not $m.Success) { return @{ Props = $props; Body = $Text } }
    $key = $null
    foreach ($line in ($m.Groups[1].Value -split '\r?\n')) {
        $kv = [regex]::Match($line, '^([^\s#:\-][^:]*):\s*(.*)$')
        if ($kv.Success) {
            $key = $kv.Groups[1].Value.Trim()
            $v = $kv.Groups[2].Value.Trim()
            $items = New-Object System.Collections.Generic.List[string]
            if ($v -match '^\[(?!\[)(.*)\]$') {
                foreach ($x in ($Matches[1] -split ',')) { if ($x.Trim()) { $items.Add($x.Trim().Trim('"', "'")) } }
            } elseif ($v -and $v -notmatch '^[>|][-+]?$') {
                $items.Add($v.Trim('"', "'"))
            }
            $props[$key] = $items
        } elseif ($key -and $line -match '^\s*-\s+(.*)$') {
            $props[$key].Add($Matches[1].Trim().Trim('"', "'"))
        }
    }
    return @{ Props = $props; Body = $Text.Substring($m.Length) }
}

function Get-Prop {
    param($Props, [string]$Key)
    $k = $Props.Keys | Where-Object { $_ -ieq $Key } | Select-Object -First 1
    if ($k) { return @($Props[$k]) } else { return @() }
}

# A colour value: the alias of a wikilink, else its basename without the suffix, else the text.
function Get-ColourName {
    param([string]$Value)
    $m = [regex]::Match($Value, '\[\[([^\]|#]*)(?:#[^\]|]*)?(?:\|([^\]]*))?\]\]')
    if (-not $m.Success) { return $Value.Trim() }
    if ($m.Groups[2].Success -and $m.Groups[2].Value.Trim()) { return $m.Groups[2].Value.Trim() }
    $base = ($m.Groups[1].Value -split '/')[-1] -replace '\.md$', ''
    if ($ColourSuffix -and $base.EndsWith($ColourSuffix, [StringComparison]::OrdinalIgnoreCase)) {
        $base = $base.Substring(0, $base.Length - $ColourSuffix.Length)
    }
    return $base.Trim()
}

$wikiNames = @{}
$wikiPrefix = ($WikiFolder -replace '\\', '/').Trim('/')
if ($wikiPrefix -and $VaultRoot) {
    $wikiAbs = Join-Path $VaultRoot $wikiPrefix
    if (Test-Path -LiteralPath $wikiAbs -PathType Container) {
        foreach ($f in Get-ChildItem -LiteralPath $wikiAbs -Filter '*.md' -File -Recurse) { $wikiNames[$f.BaseName.ToLowerInvariant()] = $true }
    }
}

function Get-PageFindings {
    param([string]$File, [string]$Rel)
    $out = New-Object System.Collections.Generic.List[object]
    $base = [System.IO.Path]::GetFileNameWithoutExtension($File)
    foreach ($n in Get-NameFindings -PageName $base) { $out.Add(@('name', $n)) }

    $text = [System.IO.File]::ReadAllText($File, [System.Text.Encoding]::UTF8)
    $fm = Read-Frontmatter -Text $text
    $lines = @($fm.Body -split '\r?\n')

    # Lines outside fenced code, with their index.
    $plain = New-Object System.Collections.Generic.List[object]
    $openMarker = ''
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $l = $lines[$i]
        if ($l -match '^\s*(```|~~~)') {
            if (-not $openMarker) { $openMarker = $Matches[1] } elseif ($Matches[1] -eq $openMarker) { $openMarker = '' }
            continue
        }
        if (-not $openMarker) { $plain.Add([pscustomobject]@{ I = $i; Text = $l }) }
    }

    # --- shape: h1 and lead
    $h1 = $plain | Where-Object { $_.Text -match '^#\s+\S' } | Select-Object -First 1
    if (-not $h1) { $out.Add(@('shape', 'has no h1: the page opens with "# ' + $base + '"')) }
    else {
        $h1Text = ($h1.Text -replace '^#\s+', '').Trim()
        if ($h1Text -cne $base) { $out.Add(@('shape', "h1 '$h1Text' is not the file name '$base'")) }
        $lead = $plain | Where-Object { $_.I -gt $h1.I -and $_.Text.Trim() } | Select-Object -First 1
        if (-not $lead -or $lead.Text -match '^\s*(#|>)') { $out.Add(@('shape', 'has no lead paragraph under the h1')) }
        elseif (-not $lead.Text.TrimStart().StartsWith("**$base**", [StringComparison]::Ordinal)) {
            $out.Add(@('shape', "the lead does not open with the name in bold (**$base**)"))
        }
    }

    # --- shape: headings, contents callout, end order
    $heads = @($plain | Where-Object { $_.Text -match '^(#{2,3})\s+(.+?)\s*#*\s*$' } | ForEach-Object {
        $null = $_.Text -match '^(#{2,3})\s+(.+?)\s*#*\s*$'
        [pscustomobject]@{ I = $_.I; Level = $Matches[1].Length; Text = (($Matches[2] -replace '[*_`]', '') -replace '[#|^\[\]]', '').Trim() }
    })
    $h2 = @($heads | Where-Object { $_.Level -eq 2 })
    if ($TocTitle -and $h2.Count -ge 2) {
        $tocStart = $plain | Where-Object { $_.Text -match ('^>\s*\[![^\]]+\][+-]?\s+' + [regex]::Escape($TocTitle) + '\s*$') } | Select-Object -First 1
        if (-not $tocStart) { $out.Add(@('shape', "has no '$TocTitle' callout (> [!abstract]+ $TocTitle) for its $($h2.Count) sections")) }
        else {
            $links = New-Object System.Collections.Generic.List[string]
            for ($i = $tocStart.I + 1; $i -lt $lines.Count -and $lines[$i] -match '^>'; $i++) {
                $m = [regex]::Match($lines[$i], '\[\[#([^\]|]+)')
                if ($m.Success) { $links.Add($m.Groups[1].Value.Trim()) }
            }
            $want = @($heads | ForEach-Object { $_.Text })
            $missing = @($want | Where-Object { $links -notcontains $_ })
            $extra = @($links | Where-Object { $want -notcontains $_ })
            if ($missing.Count) { $out.Add(@('shape', "'$TocTitle' misses $($missing -join ', ')")) }
            if ($extra.Count) { $out.Add(@('shape', "'$TocTitle' lists $($extra -join ', '), which is no heading")) }
            if (-not $missing.Count -and -not $extra.Count -and (($links -join "`n") -cne ($want -join "`n"))) {
                $out.Add(@('shape', "'$TocTitle' is not in page order"))
            }
            if ($h2.Count -and $tocStart.I -gt $h2[0].I) { $out.Add(@('shape', "'$TocTitle' stands below the first section; it goes under the lead")) }
        }
    }
    $logHead = $h2 | Where-Object { $LogHeading -icontains $_.Text } | Select-Object -First 1
    if ($SeeAlsoHeading) {
        $see = $h2 | Where-Object { $_.Text -ieq $SeeAlsoHeading } | Select-Object -First 1
        if (-not $see) { $out.Add(@('shape', "has no '## $SeeAlsoHeading' section")) }
        elseif ($logHead) {
            if ($h2[-1].I -ne $logHead.I -or $h2[-2].I -ne $see.I) { $out.Add(@('shape', "'## $SeeAlsoHeading' and then '## $($logHead.Text)' are not the last two sections")) }
        } elseif ($h2[-1].I -ne $see.I) { $out.Add(@('shape', "'## $SeeAlsoHeading' is not the last section before the log trail")) }
    }
    if ($LogHeading.Count -and -not $logHead) { $out.Add(@('shape', "has no '## $($LogHeading[0])' trail: a change to a chapter writes its log")) }

    # --- body links
    $bodyText = ($plain | ForEach-Object { $_.Text }) -join "`n"
    $links = @([regex]::Matches($bodyText, '!?\[\[([^\]|#]*)(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]') | ForEach-Object { ($_.Groups[1].Value -replace '\\', '/').Trim() } | Where-Object { $_ })
    $isColour = {
        param([string]$Target)
        $b = ($Target -split '/')[-1] -replace '\.md$', ''
        return ($ColourSuffix -and $b.EndsWith($ColourSuffix, [StringComparison]::OrdinalIgnoreCase))
    }
    $colourLinks = @($links | Where-Object { & $isColour $_ })
    if ($wikiPrefix) {
        $wiki = @($links | Where-Object { -not (& $isColour $_) } | Where-Object {
            $_.StartsWith("$wikiPrefix/", [StringComparison]::OrdinalIgnoreCase) -or
            ($_ -notmatch '/' -and $wikiNames.ContainsKey(($_ -replace '\.md$', '').ToLowerInvariant()))
        })
        if (-not $wiki.Count) { $out.Add(@('wiki', "links no Wiki subject under '$wikiPrefix'")) }
    }
    if ($colourLinks.Count) { $out.Add(@('hint', "the body links the colour article $(($colourLinks | Select-Object -Unique) -join ', '); the colour property already carries it")) }

    # --- tension and colour
    if ($OpenColour.Count -or $SettlingColour.Count) {
        $tRaw = (Get-Prop $fm.Props $TensionProperty | Select-Object -First 1)
        $colours = @(Get-Prop $fm.Props $ColourProperty | ForEach-Object { Get-ColourName $_ } | Where-Object { $_ })
        $t = $null
        if ($tRaw -and "$tRaw" -match '(\d+)\s*$') { $t = [int]$Matches[1] }
        if ($null -ne $t) {
            if (-not $colours.Count) { $out.Add(@('colour', "has $TensionProperty $t but no $ColourProperty")) }
            $want = if ($t -ge $OpenThreshold) { $OpenColour } else { $SettlingColour }
            $kind = if ($t -ge $OpenThreshold) { 'an open colour' } else { 'a settling colour' }
            foreach ($c in $colours) {
                if (($OpenColour + $SettlingColour) -notcontains $c) { $out.Add(@('colour', "'$c' is no colour of the model")) }
                elseif ($want -notcontains $c) { $out.Add(@('colour', "$TensionProperty $t takes $kind, not '$c'")) }
            }
        }
        foreach ($pr in $pairs) {
            if (($colours -contains $pr[0]) -and ($colours -contains $pr[1])) { $out.Add(@('colour', "'$($pr[0])' and '$($pr[1])' never go together")) }
        }
    }

    # --- research hint
    if ($CitationShare -gt 0) {
        $skip = @($LogHeading) + @($SeeAlsoHeading)
        $paras = New-Object System.Collections.Generic.List[string]
        $buf = New-Object System.Collections.Generic.List[string]
        $section = ''
        foreach ($p in $plain) {
            if ($p.Text -match '^##\s+(.+?)\s*$') { $section = $Matches[1].Trim() }
            $content = $p.Text.Trim() -and $p.Text -notmatch '^\s*(#|>)' -and ($skip -inotcontains $section)
            if ($content) { $buf.Add($p.Text) }
            elseif ($buf.Count) { $paras.Add($buf -join ' '); $buf.Clear() }
        }
        if ($buf.Count) { $paras.Add($buf -join ' ') }
        $cite = '\(\p{Lu}[\p{L}''\-]+(?:\s+(?:et al\.|&|and|en|und)\s*(?:\p{Lu}[\p{L}''\-]+)?)?,?\s+(?:1[89]|20)\d{2}[a-z]?\)|\bet al\.'
        $cited = @($paras | Where-Object { [regex]::IsMatch($_, $cite) }).Count
        if ($paras.Count -and $cited -ge 2 -and ($cited / $paras.Count) -ge $CitationShare) {
            $out.Add(@('hint', "$cited of $($paras.Count) paragraphs cite sources: likely research that belongs in Wiki, with only the owner's part kept here"))
        }
    }
    return , $out
}

# --- run ----------------------------------------------------------------------------------------
$errors = 0; $hints = 0
$counts = [ordered]@{ 'name' = 0; 'shape' = 0; 'wiki' = 0; 'colour' = 0; 'hint' = 0 }
function Write-Finding { param([string]$Check, [string]$Rel, [string]$Msg)
    Write-Output "${Check}: $Rel -- $Msg"
    $counts[$Check]++
}

if ($PSCmdlet.ParameterSetName -eq 'Name') {
    Write-Output "obsidian-mine-audit: name '$Name' checked."
    foreach ($n in Get-NameFindings -PageName $Name) { Write-Finding 'name' $Name $n }
} else {
    $target = if ($PSCmdlet.ParameterSetName -eq 'Path') { $Path } else { $Folder }
    if (-not [System.IO.Path]::IsPathRooted($target)) {
        Write-Host "[REFUSED] -$($PSCmdlet.ParameterSetName) must be an absolute path, got '$target' -- nothing was read."
        exit 1
    }
    if ($PSCmdlet.ParameterSetName -eq 'Path') {
        if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { Write-Host "[REFUSED] no page at '$Path' -- nothing was read."; exit 1 }
        $files = @(Get-Item -LiteralPath $Path)
        Write-Output "obsidian-mine-audit: 1 page read: '$($files[0].BaseName)'."
        $root = $files[0].DirectoryName
    } else {
        if (-not (Test-Path -LiteralPath $Folder -PathType Container)) { Write-Host "[REFUSED] no folder at '$Folder' -- nothing was read."; exit 1 }
        $root = (Resolve-Path -LiteralPath $Folder).Path.TrimEnd('\', '/')
        $files = @(Get-ChildItem -LiteralPath $root -Filter '*.md' -File -Recurse | Where-Object {
            $parts = $_.FullName.Substring($root.Length + 1) -split '[\\/]'
            $_.Name -ne '_rules.md' -and
            -not ($parts | Where-Object { $_.StartsWith('.') }) -and
            $_.BaseName -ne $_.Directory.Name
        } | Sort-Object FullName)
        Write-Output "obsidian-mine-audit: $($files.Count) page(s) read under '$root'."
    }
    foreach ($f in $files) {
        $rel = if ($f.FullName.StartsWith("$root\") -or $f.FullName.StartsWith("$root/")) { ($f.FullName.Substring($root.Length + 1) -replace '\\', '/') -replace '\.md$', '' } else { $f.BaseName }
        foreach ($x in (Get-PageFindings -File $f.FullName -Rel $rel)) { Write-Finding $x[0] $rel $x[1] }
    }
}

$errors = $counts['name'] + $counts['shape'] + $counts['wiki'] + $counts['colour']
Write-Output ("totals: " + (($counts.Keys | ForEach-Object { "$_ $($counts[$_])" }) -join ', '))
if ($errors) { exit 2 }
exit 0
