<#
.SYNOPSIS
    Counts the words in a dossier page body, the same way for every writer (#4371).

.DESCRIPTION
    A life hub keeps a word-count property on each dossier so the owner can see which one nears the
    split limit. Ian and every skill that writes into a dossier recount after the write, and they all
    call this one counter so the number means the same thing whoever wrote last.

    The rule, in order:
      1. A markdown link or image keeps its text and loses its URL: [text](url) -> text.
      2. Every tag goes, attributes and all: <page url="...">Title</page> -> Title. This is how
         notion-fetch renders mentions, callouts and tables.
      3. A bare URL goes, and so does an HTML entity (&nbsp;, &#160;).
      4. A code fence keeps its content and loses its marker and language name.
      5. What is left is split on whitespace, and a token counts when it holds a letter or a digit.
         So '-', '|', '#', '**' and '---' are not words; '**bold**' and '2026-11-20' are one each.

    It reads a file (-Path) or a string (-Text), prints the count on the first line and, with
    -Threshold, a second line when the count is above it. It writes nothing and calls nothing.

    A dossier kept in a markdown vault is a file whose properties sit in a YAML frontmatter block
    above the body (#4584). -SkipFrontmatter drops that block before counting, so the property keys
    and values (the word count itself among them) are never counted as words.

    A section that is navigation rather than text the owner wrote, such as the trail of linked log notes
    under a dossier's Log heading, is left out with -SkipSection (#5375): measured in a consumer, that
    list was 12% of a dossier's count and grows with every log. Remove-DossierSection does it, and
    dossier-audit lifts it beside Get-DossierWordCount, so the two count by the same rule.

.PARAMETER Path
    A file holding the page body, as notion-fetch returned it. Read as UTF-8.

.PARAMETER Text
    The page body itself, for a short page.

.PARAMETER Threshold
    The owner's split limit, from the settings page. When the count is above it, a second line says so.

.PARAMETER SkipFrontmatter
    Drop a leading YAML frontmatter block (a first line '---' up to the next line '---') before
    counting. For a vault file; a Notion body has none, and without the switch nothing is dropped.

.PARAMETER SkipSection
    The '## ' heading(s) whose section is left out of the count (comma-separated, matched exactly and
    case-insensitively, bold or code marks ignored): from the heading up to the next '# ' or '## '
    heading, so its '### ' subheadings go with it. A heading inside a code fence is content. Without it
    nothing is dropped.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File count-words.ps1 -Path body.md -Threshold 1500

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File count-words.ps1 -Path 'Dossiers\Health.md' -SkipFrontmatter -SkipSection 'Log,Logbook' -Threshold 1500
#>
[CmdletBinding(DefaultParameterSetName = 'Path')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Path', Position = 0)][string]$Path,
    [Parameter(Mandatory, ParameterSetName = 'Text')][AllowEmptyString()][string]$Text,
    [int]$Threshold = 0,
    [switch]$SkipFrontmatter,
    [string[]]$SkipSection = @()
)
$ErrorActionPreference = 'Stop'

function Get-DossierWordCount {
    param([AllowEmptyString()][string]$Body)
    if ([string]::IsNullOrWhiteSpace($Body)) { return 0 }
    $t = $Body
    $t = [regex]::Replace($t, '!?\[([^\]]*)\]\([^)]*\)', '$1')
    # Only a tag-shaped '<...>' goes, so 'x < 5 and y > 3' in prose keeps its words.
    $t = [regex]::Replace($t, '<!--.*?-->', ' ', 'Singleline')
    $t = [regex]::Replace($t, '</?[A-Za-z][A-Za-z0-9:_-]*(?:\s[^<>]*)?/?>', ' ')
    $t = [regex]::Replace($t, '(?i)\b(?:https?|ftp)://\S+', ' ')
    $t = [regex]::Replace($t, '&(?:[a-zA-Z]+|#\d+|#x[0-9a-fA-F]+);', ' ')
    $t = [regex]::Replace($t, '(?m)^\s*(```|~~~)\S*', ' ')
    $n = 0
    foreach ($tok in ($t -split '\s+')) {
        if ($tok -match '[\p{L}\p{N}]') { $n++ }
    }
    return $n
}

function Remove-DossierSection {
    param([AllowEmptyString()][string]$Body, [string[]]$Heading = @())
    if ([string]::IsNullOrEmpty($Body) -or -not $Heading.Count) { return $Body }
    $out = New-Object System.Collections.Generic.List[string]
    $skipping = $false
    # A fence closes only on the marker that opened it, the rule dossier-audit's Get-Sections keeps.
    $openMarker = ''
    foreach ($line in ($Body -split '\r?\n')) {
        if ($line -match '^\s*(```|~~~)') {
            if (-not $openMarker) { $openMarker = $Matches[1] }
            elseif ($Matches[1] -eq $openMarker) { $openMarker = '' }
        } elseif (-not $openMarker -and $line -match '^(#{1,2})\s+(.+?)\s*#*\s*$') {
            $level = $Matches[1]
            $name = ($Matches[2] -replace '[*_`]', '').Trim()
            $skipping = ($level -eq '##') -and [bool]($Heading | Where-Object { $_ -ieq $name })
        }
        if (-not $skipping) { $out.Add($line) }
    }
    return ($out -join "`n")
}

$SkipSection = @($SkipSection | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })

if ($PSCmdlet.ParameterSetName -eq 'Path') {
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        Write-Host "[ERROR] no file at '$Path' -- nothing was counted."
        exit 1
    }
    $Text = [System.IO.File]::ReadAllText((Resolve-Path -LiteralPath $Path).Path, [System.Text.Encoding]::UTF8)
}

if ($SkipFrontmatter -and $Text) {
    # Only a block that opens on the very first line is frontmatter; a '---' rule further down is body.
    $Text = [regex]::Replace($Text, '\A---[ \t]*\r?\n(?:.*?\r?\n)?---[ \t]*(?:\r?\n|\z)', '', 'Singleline')
}

$Text = Remove-DossierSection -Body $Text -Heading $SkipSection
$count = Get-DossierWordCount -Body $Text
Write-Output $count
if ($Threshold -gt 0 -and $count -gt $Threshold) {
    Write-Output "OVER: $count words is above the split threshold of $Threshold -- flag it: propose a split along a section that is its own topic, or say in one line why it stays long."
}
exit 0
