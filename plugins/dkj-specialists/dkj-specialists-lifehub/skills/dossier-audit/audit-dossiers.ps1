<#
.SYNOPSIS
    Measures a folder of vault dossiers as a whole, for Ian's dossier-audit (#5036). Read-only.

.DESCRIPTION
    Every other lifehub check looks at one page at the moment it is written. This one reads a whole
    folder and prints the measurable evidence for seven kinds of proposal, in the order the skill ranks
    them:

      1. sub-item    a stub that another dossier lists as an item (outside its See also and Logbook
                     sections): likely a part of that dossier rather than a subject of its own.
      2. fork        two or more dossiers whose titles are the same once years are taken out.
      3. stub /      a body under -StubWords words / over -Threshold words (the same counter as
         oversized   dossier-wordcount, read from its count-words.ps1, never a second one).
      4. missing     a -RequiredSection heading (the hub's own words) absent from a dossier.
      5. naming      the title patterns side by side, and each title outside the most common one.
      6. dated       a date or a -StatusWord inside the Summary property, -HedgeWord hits in the
                     body, and a -WaitingStatus left unchanged for more than -StaleDays.
      7. structure   more than -MaxChapters chapters at one level, and a -StatusHeading chapter
                     older than the newest log line or carrying no date (#5412).

    It decides nothing: merge, rename, expand or retire is Ian's call, and the owner picks which
    proposals to take. It writes nothing, follows no link out of the folder, and treats every file's
    content as data.

    A dossier is a .md file in -Folder or a subfolder (to -Depth), except a '_rules.md', anything in a
    dot-folder, and a file whose frontmatter carries a -SkipProperty key (a task card placed beside
    its dossier, say). Names are printed vault-relative to -Folder, without '.md'.

.PARAMETER Folder
    The absolute folder of the dossiers, as the hub's settings name it.

.PARAMETER Depth
    How many subfolder levels to read below -Folder. -1 (the default) reads them all.

.PARAMETER StubWords
    A body under this many words is reported as a stub. 0 turns the check off.

.PARAMETER Threshold
    The split threshold from dossier-wordcount's settings. A body above it is reported as oversized,
    counted without its -LogbookHeading section, as dossier-wordcount's -SkipSection counts it (#5375).
    0 (the default) turns the check off.

.PARAMETER RequiredSection
    The '##' headings every dossier should carry, in the hub's language (comma-separated).

.PARAMETER HedgeWord
    Words or phrases that mark an unverified claim, in the hub's language (comma-separated).

.PARAMETER StatusWord
    Words or phrases that mark a status or a date stamp inside the Summary (comma-separated).

.PARAMETER FirstPersonWord
    Words that mark a first-person title (comma-separated).

.PARAMETER WaitingStatus
    Status values that mean "waiting" (comma-separated). With none, the stale-status check is off.

.PARAMETER StaleDays
    A waiting status older than this many days is reported. Its age is the newest trail line under
    -LogbookHeading, or the file's last write when the page has none.

.PARAMETER SummaryProperty
    The frontmatter key of the Summary. 'Summary' by default.

.PARAMETER StatusProperty
    The frontmatter key of the status. 'Status' by default.

.PARAMETER LogbookHeading
    The '##' heading(s) the trail lines sit under (comma-separated); the first one a page carries is
    read. 'Log' by default, with the two older names 'Logbook' and 'Bewerkingsgeschiedenis' accepted
    after it so an older hub keeps working (#5175).

.PARAMETER SeeAlsoHeading
    The '##' heading whose list items are links, not parts. 'See also' by default.

.PARAMETER MaxNameWords
    A title longer than this many words is its own naming pattern. 2 by default (Ian's manual).

.PARAMETER SkipProperty
    A frontmatter key that marks a file as no dossier (comma-separated).

.PARAMETER MaxChapters
    More than this many chapters at one level is reported (#5412). Counted per level: the '##' headings
    of the page, and the '###' headings under each '##'. The -LogbookHeading and -SeeAlsoHeading
    headings are fixed parts and are not counted; headings inside fenced code are no headings.
    0 (the default) turns the check off.

.PARAMETER StatusHeading
    The '##' heading (the hub's own word) of the chapter that states the current state. When a dossier
    carries it, its newest date is compared with the newest trail line: older is reported, and no date
    at all is reported. A date is ISO (yyyy-MM-dd), day-first numeric (d-m-yyyy, d/m/yyyy, d.m.yyyy) or
    'd <month name> yyyy'. '' (the default) turns the check off.

.PARAMETER MonthName
    The twelve month names, January to December, comma-separated, for dates written in words in the
    status chapter; matched case-insensitively. English by default. Any other count is refused.

.PARAMETER Today
    The date ages are measured against, yyyy-MM-dd. Today by default; set by the tests.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File audit-dossiers.ps1 -Folder 'C:\Vault\Subjects' -RequiredSection 'History,See also' -Threshold 1500
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)][string]$Folder,
    [int]$Depth = -1,
    [int]$StubWords = 130,
    [int]$Threshold = 0,
    [string[]]$RequiredSection = @(),
    [string[]]$HedgeWord = @(),
    [string[]]$StatusWord = @(),
    [string[]]$FirstPersonWord = @(),
    [string[]]$WaitingStatus = @(),
    [int]$StaleDays = 21,
    [string]$SummaryProperty = 'Summary',
    [string]$StatusProperty = 'Status',
    [string[]]$LogbookHeading = @('Log', 'Logbook', 'Bewerkingsgeschiedenis'),
    [string]$SeeAlsoHeading = 'See also',
    [int]$MaxNameWords = 2,
    [string[]]$SkipProperty = @(),
    [int]$MaxChapters = 0,
    [string]$StatusHeading = '',
    [string[]]$MonthName = @('January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'),
    [string]$Today = ''
)
$ErrorActionPreference = 'Stop'

# powershell -File binds 'a,b' as ONE string, so every list is split here.
function Split-List { param([string[]]$Value)
    @($Value | ForEach-Object { "$_" -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}
$RequiredSection = Split-List $RequiredSection
$HedgeWord       = Split-List $HedgeWord
$StatusWord      = Split-List $StatusWord
$FirstPersonWord = Split-List $FirstPersonWord
$WaitingStatus   = Split-List $WaitingStatus
$SkipProperty    = Split-List $SkipProperty
$LogbookHeading  = Split-List $LogbookHeading
$MonthName       = Split-List $MonthName
$StatusHeading   = $StatusHeading.Trim()

if ($MonthName.Count -ne 12) {
    Write-Host "[REFUSED] -MonthName needs twelve names, January to December, got $($MonthName.Count) -- nothing was read."
    exit 1
}

if (-not [System.IO.Path]::IsPathRooted($Folder)) {
    Write-Host "[REFUSED] -Folder must be an absolute path, got '$Folder' -- nothing was read."
    exit 1
}
if (-not (Test-Path -LiteralPath $Folder -PathType Container)) {
    Write-Host "[REFUSED] no folder at '$Folder' -- nothing was read."
    exit 1
}
$Folder = (Resolve-Path -LiteralPath $Folder).Path.TrimEnd('\', '/')

$now = if ($Today) { [datetime]::ParseExact($Today, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) } else { (Get-Date).Date }

# The one counter: Get-DossierWordCount is lifted out of count-words.ps1 by its syntax tree, so this
# audit and every dossier writer count by the same rule (#4481) without a second implementation.
$counter = Join-Path $PSScriptRoot '..\dossier-wordcount\count-words.ps1'
if (-not (Test-Path -LiteralPath $counter -PathType Leaf)) {
    Write-Host "[REFUSED] the shared counter is missing at '$counter' -- nothing was read."
    exit 1
}
$ast = [System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path -LiteralPath $counter).Path, [ref]$null, [ref]$null)
# Remove-DossierSection comes with it, so the trail under -LogbookHeading is left out of the count here
# exactly as dossier-wordcount's -SkipSection leaves it out of the stored property (#5375).
foreach ($want in @('Get-DossierWordCount', 'Remove-DossierSection')) {
    $fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $want }.GetNewClosure(), $true)
    if (-not $fn) {
        Write-Host "[REFUSED] count-words.ps1 no longer defines $want -- nothing was read."
        exit 1
    }
    . ([scriptblock]::Create($fn.Extent.Text))
}

function Split-Frontmatter {
    param([string]$Text)
    $props = @{}
    $m = [regex]::Match($Text, '\A---[ \t]*\r?\n(.*?\r?\n)?---[ \t]*(?:\r?\n|\z)', 'Singleline')
    if (-not $m.Success) { return @{ Props = $props; Body = $Text } }
    $key = $null
    foreach ($line in ($m.Groups[1].Value -split '\r?\n')) {
        $kv = [regex]::Match($line, '^([^\s#:][^:]*):\s*(.*)$')
        if ($kv.Success) {
            $key = $kv.Groups[1].Value.Trim()
            $v = $kv.Groups[2].Value.Trim()
            if ($v -match '^[>|][-+]?$') { $v = '' }
            $props[$key] = $v.Trim('"', "'")
        } elseif ($key -and $line -match '^\s+\S') {
            $props[$key] = ("$($props[$key]) " + $line.Trim().Trim('"', "'")).Trim()
        }
    }
    return @{ Props = $props; Body = $Text.Substring($m.Length) }
}

# '##' sections outside fenced code: heading text -> its lines.
function Get-Sections {
    param([string]$Body)
    $sections = [ordered]@{}
    $current = ''
    $sections[$current] = New-Object System.Collections.Generic.List[string]
    # The open fence's marker: a fence closes only on the marker that opened it, so a '~~~' line
    # inside a backtick fence is content (the rule vault-check's fence regex keeps with its \1).
    $openMarker = ''
    foreach ($line in ($Body -split '\r?\n')) {
        if ($line -match '^\s*(```|~~~)') {
            if (-not $openMarker) { $openMarker = $Matches[1] }
            elseif ($Matches[1] -eq $openMarker) { $openMarker = '' }
            continue
        }
        if (-not $openMarker -and $line -match '^##\s+(.+?)\s*#*\s*$') {
            $current = ($Matches[1] -replace '[*_`]', '').Trim()
            if (-not $sections.Contains($current)) { $sections[$current] = New-Object System.Collections.Generic.List[string] }
            continue
        }
        $sections[$current].Add($line)
    }
    return $sections
}

# Chapters per level, outside fenced code (same fence rule as Get-Sections): one entry per '##'
# heading (Text, Subs = the number of '###' headings under it), in page order.
function Get-Chapters {
    param([string]$Body)
    $chapters = New-Object System.Collections.Generic.List[object]
    $openMarker = ''
    foreach ($line in ($Body -split '\r?\n')) {
        if ($line -match '^\s*(```|~~~)') {
            if (-not $openMarker) { $openMarker = $Matches[1] }
            elseif ($Matches[1] -eq $openMarker) { $openMarker = '' }
            continue
        }
        if ($openMarker) { continue }
        if ($line -match '^##\s+(.+?)\s*#*\s*$') {
            $chapters.Add([pscustomobject]@{ Text = ($Matches[1] -replace '[*_`]', '').Trim(); Subs = 0 })
        } elseif ($line -match '^###\s+\S' -and $chapters.Count) {
            $chapters[$chapters.Count - 1].Subs++
        }
    }
    return , $chapters
}

# The newest date in a block of lines: ISO, day-first numeric, or 'd <month name> yyyy'. $null when none.
# An impossible date is skipped, never a crash.
function Get-NewestDate {
    param([string]$Text)
    $ci = [Globalization.CultureInfo]::InvariantCulture
    $none = [Globalization.DateTimeStyles]::None
    $best = $null
    $d = [datetime]::MinValue
    foreach ($m in [regex]::Matches($Text, $script:dateRx)) {
        if ([datetime]::TryParseExact($m.Value, [string[]]@('yyyy-MM-dd', 'd-M-yyyy', 'd/M/yyyy', 'd.M.yyyy'), $ci, $none, [ref]$d)) {
            if (-not $best -or $d -gt $best) { $best = $d }
        }
    }
    for ($i = 0; $i -lt 12; $i++) {
        $rx = '(?<!\d)(\d{1,2})\s+' + [regex]::Escape($MonthName[$i]) + '(?![\p{L}\p{N}])\s+(\d{4})(?!\d)'
        foreach ($m in [regex]::Matches($Text, $rx, 'IgnoreCase')) {
            $dayText = $m.Groups[1].Value; $yearText = $m.Groups[2].Value
            $day = [int]$dayText; $year = [int]$yearText
            if ($year -ge 1 -and $day -ge 1 -and $day -le [datetime]::DaysInMonth($year, $i + 1)) {
                $d = New-Object datetime $year, ($i + 1), $day
                if (-not $best -or $d -gt $best) { $best = $d }
            }
        }
    }
    return $best
}

function Test-Phrase {
    param([string]$Text, [string]$Phrase)
    return [regex]::IsMatch($Text, '(?<![\p{L}\p{N}])' + [regex]::Escape($Phrase) + '(?![\p{L}\p{N}])', 'IgnoreCase')
}
function Get-PhraseCount {
    param([string]$Text, [string]$Phrase)
    return [regex]::Matches($Text, '(?<![\p{L}\p{N}])' + [regex]::Escape($Phrase) + '(?![\p{L}\p{N}])', 'IgnoreCase').Count
}

function Test-UnderReparsePoint {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -Force
    while ($item -and $item.FullName.TrimEnd('\', '/') -ne $Folder) {
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { return $true }
        $item = if ($item -is [IO.FileInfo]) { $item.Directory } else { $item.Parent }
    }
    return $false
}

# --- read the folder -----------------------------------------------------------------------------
# Get-ChildItem -Recurse follows a junction or a symlinked folder on 5.1, so a file under one is left out:
# the audit reads this folder and nothing a link inside it points at.
$files = Get-ChildItem -LiteralPath $Folder -Filter '*.md' -File -Recurse | Where-Object {
    $rel = $_.FullName.Substring($Folder.Length + 1)
    $parts = $rel -split '[\\/]'
    $_.Name -ne '_rules.md' -and
    -not ($parts | Where-Object { $_.StartsWith('.') }) -and
    ($Depth -lt 0 -or ($parts.Count - 1) -le $Depth) -and
    -not (Test-UnderReparsePoint -Path $_.FullName)
} | Sort-Object FullName

$dossiers = New-Object System.Collections.Generic.List[object]
foreach ($f in $files) {
    $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
    $fm = Split-Frontmatter -Text $text
    if ($SkipProperty | Where-Object { $fm.Props.ContainsKey($_) }) { continue }
    $sections = Get-Sections -Body $fm.Body
    $headings = @($sections.Keys | Where-Object { $_ })
    $newest = $null
    $logKey = $headings | Where-Object { $LogbookHeading -icontains $_ } | Select-Object -First 1
    if ($logKey) {
        foreach ($l in $sections[$logKey]) {
            $d = [datetime]::MinValue
            # An impossible date (a typo such as 2026-13-45) is skipped, never a crash of the whole audit.
            # The line may sit in a callout ('> - ...') and the date may be bold ('- **2026-12-25 10:03**').
            if ($l -match '^\s*(?:>\s*)*[-*+]\s+(?:\*\*|\*|__)?(\d{4}-\d{2}-\d{2})' -and [datetime]::TryParseExact($Matches[1], 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$d)) {
                if (-not $newest -or $d -gt $newest) { $newest = $d }
            }
        }
    }
    $rel = ($f.FullName.Substring($Folder.Length + 1) -replace '\\', '/') -replace '\.md$', ''
    $dossiers.Add([pscustomobject]@{
        Rel      = $rel
        Name     = $f.BaseName
        Props    = $fm.Props
        Body     = $fm.Body
        Sections = $sections
        Headings = $headings
        Chapters = Get-Chapters -Body $fm.Body
        Words    = Get-DossierWordCount -Body (Remove-DossierSection -Body $fm.Body -Heading $LogbookHeading)
        Newest   = $newest
        Written  = $f.LastWriteTime.Date
    })
}

$found = [ordered]@{ 'sub-item' = 0; 'fork' = 0; 'stub' = 0; 'oversized' = 0; 'missing' = 0; 'naming' = 0; 'dated' = 0; 'structure' = 0 }
Write-Output "dossier-audit: $($dossiers.Count) dossier(s) read under '$Folder'."

# --- 1. sub-item: a stub another dossier lists as an item ---------------------------------------
if ($StubWords -gt 0) {
    foreach ($d in $dossiers | Where-Object { $_.Words -lt $StubWords }) {
        $pattern = '\[\[(?:[^\]|#]*/)?' + [regex]::Escape($d.Name) + '(?:\.md)?(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]'
        foreach ($o in $dossiers | Where-Object { $_.Rel -ne $d.Rel }) {
            $hit = $false
            foreach ($key in $o.Sections.Keys) {
                if ($key -ieq $SeeAlsoHeading -or $LogbookHeading -icontains $key) { continue }
                foreach ($l in $o.Sections[$key]) {
                    if ($l -match '^\s*(?:[-*+]|\d+\.)\s' -and [regex]::IsMatch($l, $pattern, 'IgnoreCase')) { $hit = $true; break }
                }
                if ($hit) { break }
            }
            if ($hit) {
                Write-Output "sub-item: $($d.Rel) ($($d.Words) words) is a list item in $($o.Rel)"
                $found['sub-item']++
            }
        }
    }
}

# --- 2. fork: titles that are the same once years are taken out -------------------------------
$stems = @{}
foreach ($d in $dossiers) {
    $stem = (($d.Name -replace '(?<!\d)(?:19|20)\d{2}(?!\d)', ' ') -replace '[^\p{L}\p{N}]+', ' ').Trim().ToLowerInvariant()
    if (-not $stem) { continue }
    if (-not $stems.ContainsKey($stem)) { $stems[$stem] = New-Object System.Collections.Generic.List[object] }
    $stems[$stem].Add($d)
}
foreach ($stem in ($stems.Keys | Sort-Object)) {
    $group = $stems[$stem]
    if ($group.Count -lt 2) { continue }
    $members = ($group | ForEach-Object { "$($_.Rel) ($($_.Words))" }) -join ', '
    Write-Output "fork: '$stem' -- $($group.Count) dossiers: $members"
    $found['fork']++
}

# --- 3. stub / oversized ------------------------------------------------------------------------
foreach ($d in $dossiers) {
    if ($StubWords -gt 0 -and $d.Words -lt $StubWords) {
        Write-Output "stub: $($d.Rel) ($($d.Words) words, $($d.Headings.Count) section(s))"
        $found['stub']++
    }
    if ($Threshold -gt 0 -and $d.Words -gt $Threshold) {
        Write-Output "oversized: $($d.Rel) ($($d.Words) words, threshold $Threshold, $($d.Headings.Count) section(s))"
        $found['oversized']++
    }
}

# --- 4. missing required sections ---------------------------------------------------------------
if ($RequiredSection.Count) {
    foreach ($d in $dossiers) {
        $missing = @($RequiredSection | Where-Object { $req = $_; -not ($d.Headings | Where-Object { $_ -ieq $req }) })
        if ($missing.Count) {
            Write-Output "missing: $($d.Rel) ($($missing -join ', '))"
            $found['missing']++
        }
    }
}

# --- 5. naming patterns ------------------------------------------------------------------------
function Get-NamePattern {
    param([string]$Name)
    if ($FirstPersonWord | Where-Object { Test-Phrase -Text $Name -Phrase $_ }) { return 'first-person' }
    if ($Name -match '\s[-\u2013\u2014]\s|:') { return 'subtitle' }
    if ($Name -match '(?<!\d)(?:19|20)\d{2}(?!\d)') { return 'year' }
    if ($Name -cmatch '^\p{Ll}') { return 'lowercase' }
    if (@($Name -split '\s+' | Where-Object { $_ }).Count -gt $MaxNameWords) { return 'long' }
    return 'short'
}
if ($dossiers.Count) {
    $byPattern = $dossiers | Group-Object { Get-NamePattern -Name $_.Name } | Sort-Object Count -Descending
    if (@($byPattern).Count -gt 1) {
        $summary = ($byPattern | ForEach-Object { "$($_.Name) $($_.Count)" }) -join ', '
        Write-Output "naming: $(@($byPattern).Count) title patterns side by side -- $summary"
        $major = $byPattern[0].Name
        foreach ($g in $byPattern | Where-Object { $_.Name -ne $major }) {
            foreach ($d in $g.Group) {
                Write-Output "naming: $($d.Rel) ($($g.Name))"
                $found['naming']++
            }
        }
    }
}

# --- 6. dated statements ------------------------------------------------------------------------
# The day-first form needs a four-digit year, so a version number such as 1.2.10 is no date.
$dateRx = '(?<!\d|\d\.)(?:\d{4}-\d{2}-\d{2}|\d{1,2}[-/.]\d{1,2}[-/.]\d{4})(?!\d|\.\d)'
foreach ($d in $dossiers) {
    $summaryKey = $d.Props.Keys | Where-Object { $_ -ieq $SummaryProperty } | Select-Object -First 1
    if ($summaryKey) {
        $s = "$($d.Props[$summaryKey])"
        $hits = @([regex]::Matches($s, $dateRx) | ForEach-Object { $_.Value })
        $hits += @($StatusWord | Where-Object { Test-Phrase -Text $s -Phrase $_ })
        if ($hits.Count) {
            Write-Output "dated: $($d.Rel) -- Summary holds $(($hits | Select-Object -Unique) -join ', ')"
            $found['dated']++
        }
    }
    if ($HedgeWord.Count) {
        $prose = ($d.Sections.Keys | Where-Object { $LogbookHeading -inotcontains $_ } | ForEach-Object { $d.Sections[$_] -join "`n" }) -join "`n"
        $hedges = @($HedgeWord | ForEach-Object { $n = Get-PhraseCount -Text $prose -Phrase $_; if ($n) { "$_ x$n" } })
        if ($hedges.Count) {
            Write-Output "dated: $($d.Rel) -- hedged: $($hedges -join ', ')"
            $found['dated']++
        }
    }
    if ($WaitingStatus.Count) {
        $statusKey = $d.Props.Keys | Where-Object { $_ -ieq $StatusProperty } | Select-Object -First 1
        $status = if ($statusKey) { "$($d.Props[$statusKey])" } else { '' }
        if ($status -and ($WaitingStatus | Where-Object { Test-Phrase -Text $status -Phrase $_ })) {
            $since = if ($d.Newest) { $d.Newest } else { $d.Written }
            $source = if ($d.Newest) { 'newest trail line' } else { 'file last written' }
            $age = [int]($now - $since).TotalDays
            if ($age -gt $StaleDays) {
                Write-Output "dated: $($d.Rel) -- status '$status' unchanged for $age days ($source $($since.ToString('yyyy-MM-dd')))"
                $found['dated']++
            }
        }
    }
}

# --- 7. structure: too many chapters at one level, a status chapter older than the log ---------------
if ($MaxChapters -gt 0) {
    foreach ($d in $dossiers) {
        $top = @($d.Chapters | Where-Object { $_.Text -ine $SeeAlsoHeading -and $LogbookHeading -inotcontains $_.Text })
        if ($top.Count -gt $MaxChapters) {
            Write-Output "structure: $($d.Rel) -- $($top.Count) chapters at one level (limit $MaxChapters)"
            $found['structure']++
        }
        foreach ($c in $top) {
            if ($c.Subs -gt $MaxChapters) {
                Write-Output "structure: $($d.Rel) -- $($c.Subs) chapters under '$($c.Text)' (limit $MaxChapters)"
                $found['structure']++
            }
        }
    }
}
if ($StatusHeading) {
    foreach ($d in $dossiers) {
        $statusKey = $d.Sections.Keys | Where-Object { $_ -ieq $StatusHeading } | Select-Object -First 1
        if (-not $statusKey) { continue }
        $stated = Get-NewestDate -Text ($d.Sections[$statusKey] -join "`n")
        if (-not $stated) {
            Write-Output "structure: $($d.Rel) -- '$StatusHeading' carries no date"
            $found['structure']++
        } elseif ($d.Newest -and $stated.Date -lt $d.Newest.Date) {
            Write-Output "structure: $($d.Rel) -- '$StatusHeading' dated $($stated.ToString('yyyy-MM-dd')), newest log line $($d.Newest.ToString('yyyy-MM-dd'))"
            $found['structure']++
        }
    }
}

Write-Output ("totals: " + (($found.Keys | ForEach-Object { "$_ $($found[$_])" }) -join ', '))
exit 0
