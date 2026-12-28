<#
.SYNOPSIS
    Tests for the lifehub dossier-audit measuring script (#5036).

.DESCRIPTION
    Builds a small fixture folder of dossiers that trips each of the seven checks once, plus files that
    must never count as a dossier, and asserts the exact finding lines. Also pins that the word count
    is the shared counter's (count-words.ps1), not a second rule, and the refusals.

    Dependency-free (no Pester), exit 1 on any failure, same style as the rest of the suite.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Skill    = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-lifehub\skills'
$Audit    = Join-Path $Skill 'dossier-audit\audit-dossiers.ps1'
$Counter  = Join-Path $Skill 'dossier-wordcount\count-words.ps1'

$script:pass = 0
$script:fail = 0
function Assert-True {
    param([bool]$Condition, [string]$Label, [string]$Detail = '')
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         $Detail" -ForegroundColor Red }
}
function Invoke-Audit {
    param([string[]]$AuditArgs)
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Audit @AuditArgs 2>&1)
    return [pscustomobject]@{ Code = $LASTEXITCODE; Lines = @($out | ForEach-Object { "$_" }) }
}
function Assert-Line {
    param($Result, [string]$Line, [string]$Label)
    Assert-True -Condition ($Result.Lines -contains $Line) -Label $Label -Detail ("missing line: '$Line'`n         got:`n           " + ($Result.Lines -join "`n           "))
}
function Assert-NoLine {
    param($Result, [string]$Pattern, [string]$Label)
    $hit = @($Result.Lines | Where-Object { $_ -match $Pattern })
    Assert-True -Condition ($hit.Count -eq 0) -Label $Label -Detail ("unexpected: " + ($hit -join ' | '))
}
function Write-Fixture {
    param([string]$Root, [string]$Rel, [string]$Text)
    $p = Join-Path $Root $Rel
    New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
    [System.IO.File]::WriteAllText($p, $Text, (New-Object System.Text.UTF8Encoding($false)))
}
function New-Words { param([int]$N, [string]$Word = 'word') (@($Word) * $N) -join ' ' }

Write-Host "== dossier-audit: the seven checks over a fixture folder ==" -ForegroundColor Cyan

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) "dossier-audit-$PID-$([guid]::NewGuid().ToString('n'))"
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
try {
    $dot = [char]0x00B7
    $full = "## History`n$(New-Words 200)`n`n## See also`n- [[Garden]]: related`n"

    # A healthy dossier: lists Seed bag as an item, and links Garden only under See also.
    Write-Fixture $tmp 'Garden.md' "---`nSummary: A garden behind the house.`nStatus: Active`n---`n# Garden`n`n## History`n$(New-Words 200)`n- [[Seed bag]] in the shed`n`n## See also`n- [[Holiday 2024]]: a trip`n"
    # A stub listed as an item in Garden -> sub-item + stub + missing (no History, no See also).
    Write-Fixture $tmp 'Seed bag.md' "---`nSummary: Seeds.`n---`n# Seed bag`n`nA bag of seeds.`n"
    # A fork: two titles that differ only by year, each a stub; Holiday 2024 is linked only from See also.
    Write-Fixture $tmp 'Trips/Holiday 2024.md' "---`nSummary: The 2024 trip, as of 2024-08-01.`n---`n## History`nshort trip`n`n## See also`n- [[Garden]]`n"
    Write-Fixture $tmp 'Trips/Holiday 2025.md' "---`nSummary: The next trip.`n---`n## History`nanother short trip`n`n## See also`n- [[Garden]]`n"
    # Oversized, hedged, and waiting for a long time per its newest trail line, under ## Log (#5175).
    Write-Fixture $tmp 'Big house.md' "---`nSummary: >-`n  The house we live in.`n  Done: roof.`nStatus: Waiting`n---`n## History`n$(New-Words 1600) probably not verified, probably.`n`n## See also`n- [[Garden]]`n`n## Log`n- 2026-10-01 $dot Update $dot roof ([[log/x|log]])`n- 2026-09-01 $dot Update $dot older`n- probably a hedge in the logbook does not count`n"
    # Titles outside the common short pattern.
    Write-Fixture $tmp 'My own bike.md' "$full"
    Write-Fixture $tmp 'Car - the old one.md' "$full"
    Write-Fixture $tmp 'Kitchen.md' "$full"
    Write-Fixture $tmp 'Attic.md' "$full"
    # Never a dossier: rules file, dot-folder, a task card carrying the skip property.
    Write-Fixture $tmp '_rules.md' "x"
    Write-Fixture $tmp '.obsidian/note.md' "x"
    Write-Fixture $tmp 'Buy paint.md' "---`nTask: yes`n---`nx`n"

    $r = Invoke-Audit @('-Folder', $tmp, '-Threshold', '1500', '-RequiredSection', 'History,See also',
        '-HedgeWord', 'probably,not verified', '-StatusWord', 'Done', '-FirstPersonWord', 'my',
        '-WaitingStatus', 'Waiting', '-StaleDays', '21', '-SkipProperty', 'Task', '-Today', '2026-12-10')

    Assert-True ($r.Code -eq 0) 'a read folder exits 0' ("exit " + $r.Code)
    Assert-Line $r "dossier-audit: 9 dossier(s) read under '$($tmp.TrimEnd('\'))'." 'rules file, dot-folder and skip-property card are no dossiers'
    Assert-Line $r 'sub-item: Seed bag (6 words) is a list item in Garden' 'a stub listed as an item elsewhere is a sub-item'
    Assert-NoLine $r '^sub-item: Trips/Holiday' 'a link under See also is no sub-item'
    Assert-Line $r "fork: 'holiday' -- 2 dossiers: Trips/Holiday 2024 (6), Trips/Holiday 2025 (7)" 'titles equal but for the year are a fork'
    Assert-Line $r 'stub: Seed bag (6 words, 0 section(s))' 'a short body is a stub, with its section count'
    Assert-True ([bool]($r.Lines -match '^oversized: Big house \(16\d\d words, threshold 1500, 3 section\(s\)\)$')) 'a body over the threshold is oversized' ($r.Lines -join ' | ')
    Assert-Line $r 'missing: Seed bag (History, See also)' 'missing required sections are named'
    Assert-NoLine $r '^missing: Garden' 'a dossier with every required section is not reported'
    Assert-Line $r 'naming: My own bike (first-person)' 'a first-person title is its own pattern'
    Assert-Line $r 'naming: Car - the old one (subtitle)' 'a dash subtitle is its own pattern'
    Assert-Line $r 'naming: Trips/Holiday 2024 (year)' 'a year in a title is its own pattern'
    Assert-NoLine $r '^naming: Kitchen ' 'a title in the common pattern is not listed'
    Assert-Line $r 'dated: Trips/Holiday 2024 -- Summary holds 2024-08-01' 'a date in the Summary is dated'
    Assert-Line $r 'dated: Big house -- Summary holds Done' 'a folded Summary is read, and a status word in it is dated'
    Assert-Line $r 'dated: Big house -- hedged: probably x2, not verified x1' 'hedge words are counted outside the Logbook only'
    Assert-Line $r "dated: Big house -- status 'Waiting' unchanged for 70 days (newest trail line 2026-10-01)" 'a stale waiting status is aged from the newest trail line'
    Assert-Line $r 'totals: sub-item 1, fork 1, stub 3, oversized 1, missing 1, naming 4, dated 4, structure 0' 'the totals line counts every finding'

    # The word count is the shared counter's, byte for byte.
    $c = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Counter -Path (Join-Path $tmp 'Seed bag.md') -SkipFrontmatter)
    Assert-True ("$($c[0])" -eq '6') 'the audit and count-words.ps1 agree on a page' ("counter said " + $c[0])
    # And on a page with a trail: the audit leaves its -LogbookHeading section out, as -SkipSection does (#5375).
    $big = @($r.Lines | Where-Object { $_ -match '^oversized: Big house \((\d+) words' }) | Select-Object -First 1
    $bigWords = if ($big -match '\((\d+) words') { $Matches[1] } else { '' }
    $c = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Counter -Path (Join-Path $tmp 'Big house.md') -SkipFrontmatter -SkipSection 'Log')
    Assert-True ("$($c[0])" -eq $bigWords) 'the audit leaves the trail out of the count, as count-words -SkipSection does' ("audit $bigWords, counter " + $c[0])
    $c = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Counter -Path (Join-Path $tmp 'Big house.md') -SkipFrontmatter)
    Assert-True ([int]"$($c[0])" -gt [int]$bigWords) 'without -SkipSection the trail counts' ("full " + $c[0] + ", audit $bigWords")

    # Checks without their settings stay quiet.
    $q = Invoke-Audit @('-Folder', $tmp, '-StubWords', '0', '-Today', '2026-12-10')
    Assert-NoLine $q '^(sub-item|stub|oversized|missing):|^dated: .*(hedged|status)' 'stub, threshold, sections, hedges and status are off without settings'

    # -Depth 0 reads the folder itself only.
    $d0 = Invoke-Audit @('-Folder', $tmp, '-Depth', '0', '-SkipProperty', 'Task')
    Assert-Line $d0 "dossier-audit: 7 dossier(s) read under '$($tmp.TrimEnd('\'))'." '-Depth 0 leaves subfolders out'

    # Review fixes: an impossible trail date, a version number, a junction out of the folder.
    # Typo keeps the older heading ## Logbook on purpose: a reader still accepts it (#5175).
    $edge = Join-Path $tmp 'edge'
    $outside = Join-Path $tmp 'outside'
    Write-Fixture $edge 'Typo.md' "---`nSummary: version 1.2.10 shipped`nStatus: Waiting`n---`n## Logbook`n- 2026-13-45 broken line`n- 2026-11-01 fine line`n"
    Write-Fixture $outside 'Elsewhere.md' "x"
    & cmd /c mklink /J "$(Join-Path $edge 'linked')" "$outside" | Out-Null
    $e = Invoke-Audit @('-Folder', $edge, '-WaitingStatus', 'Waiting', '-StaleDays', '1', '-Today', '2026-12-10')
    Assert-True ($e.Code -eq 0) 'an impossible trail date does not stop the audit' ($e.Lines -join ' | ')
    Assert-Line $e "dated: Typo -- status 'Waiting' unchanged for 39 days (newest trail line 2026-11-01)" 'an impossible trail date is skipped, the valid one ages the status'
    Assert-NoLine $e '^dated: Typo -- Summary' 'a version number in the Summary is no date'
    Assert-Line $e "dossier-audit: 1 dossier(s) read under '$edge'." 'a file under a junction is not read'
    $fence = Join-Path $tmp 'fence'
    Write-Fixture $fence 'Fenced.md' "``````text
~~~
## Inside
~~~
```````n## Real
x
"
    $fr = Invoke-Audit @('-Folder', $fence, '-RequiredSection', 'Inside,Real')
    Assert-Line $fr 'missing: Fenced (Inside)' 'a heading inside a fence is no section, and a ~~~ line inside a backtick fence does not close it'
    Remove-Item -LiteralPath $fence -Recurse -Force

    # Structure (#5412): chapter counts per level, and a status chapter against the newest log line.
    $st = Join-Path $tmp 'structure'
    function New-Chapters { param([int]$N, [string]$Prefix = '##') (1..$N | ForEach-Object { "$Prefix Chapter $_`nx`n" }) -join "`n" }
    Write-Fixture $st 'Over.md' ("# Over`n`n" + (New-Chapters 4) + "`n## Log`n- 2026-12-01 a`n`n## See also`n- [[x]]`n")
    Write-Fixture $st 'AtLimit.md' ("# At`n`n" + (New-Chapters 3) + "`n## Log`n- 2026-12-01 a`n`n## See also`n- [[x]]`n")
    Write-Fixture $st 'Subs.md' ("# Subs`n`n## Parent`n" + (New-Chapters 4 '###') + "`n## Other`n" + (New-Chapters 3 '###'))
    Write-Fixture $st 'Fenced.md' ("# Fenced`n`n" + (New-Chapters 3) + "`n``````text`n## F1`n## F2`n## F3`n``````n")
    $sr = Invoke-Audit @('-Folder', $st, '-MaxChapters', '3', '-StubWords', '0')
    Assert-Line $sr 'structure: Over -- 4 chapters at one level (limit 3)' 'more ## chapters than the limit is one line'
    Assert-NoLine $sr '^structure: AtLimit' 'exactly at the limit is no finding (Log and See also are not counted)'
    Assert-Line $sr "structure: Subs -- 4 chapters under 'Parent' (limit 3)" 'more ### chapters under one ## is a line naming the parent'
    Assert-NoLine $sr "^structure: Subs -- .*'Other'" '### at the limit under another ## is no finding'
    Assert-NoLine $sr '^structure: Fenced' 'a ## inside a fenced block is not counted'
    Assert-Line $sr 'totals: sub-item 0, fork 0, stub 0, oversized 0, missing 0, naming 0, dated 0, structure 2' 'the totals line carries the structure count'
    $s0 = Invoke-Audit @('-Folder', $st, '-StubWords', '0')
    Assert-NoLine $s0 '^structure:' '-MaxChapters 0 turns the chapter check off'

    $sd = Join-Path $tmp 'status'
    $logLine = "## Log`n- 2026-12-20 a`n- 2026-12-10 b`n"
    Write-Fixture $sd 'IsoOld.md' "## Stand`nChecked 2026-12-05.`n`n$logLine"
    Write-Fixture $sd 'Dutch.md' "## Stand`nBijgewerkt op 19 december 2026.`n`n$logLine"
    Write-Fixture $sd 'SameDay.md' "## Stand`nBijgewerkt op 20-12-2026.`n`n$logLine"
    Write-Fixture $sd 'Mei.md' "## Stand`nBijgewerkt op 12 mei 2026.`n`n$logLine"
    Write-Fixture $sd 'NoDate.md' "## Stand`nAll fine.`n`n$logLine"
    Write-Fixture $sd 'NoLog.md' "## Stand`nChecked 2026-12-05.`n"
    Write-Fixture $sd 'NoSection.md' "## Other`nx`n`n$logLine"
    Write-Fixture $sd 'Callout.md' "## Stand`nChecked 2026-12-05.`n`n## Log`n> - **2026-12-25 10:03** ``Actie`` [[Activity log/2026/x|x]]`n"
    $nl = 'januari,februari,maart,april,mei,juni,juli,augustus,september,oktober,november,december'
    $ss = Invoke-Audit @('-Folder', $sd, '-StubWords', '0', '-StatusHeading', 'Stand', '-MonthName', $nl)
    Assert-Line $ss "structure: IsoOld -- 'Stand' dated 2026-12-05, newest log line 2026-12-20" 'an ISO status date older than the newest log line is reported'
    Assert-Line $ss "structure: Dutch -- 'Stand' dated 2026-12-19, newest log line 2026-12-20" 'a date in words (the hub month names) is read'
    Assert-NoLine $ss '^structure: SameDay' 'a status dated the same day as the newest log line is no finding'
    Assert-Line $ss "structure: NoDate -- 'Stand' carries no date" 'a status chapter without a date is reported'
    Assert-NoLine $ss '^structure: NoLog' 'a dated status on a page without a log line is no finding'
    Assert-NoLine $ss '^structure: NoSection' 'a page without the status chapter is no finding'
    Assert-Line $ss "structure: Callout -- 'Stand' dated 2026-12-05, newest log line 2026-12-25" 'a callout trail line with a bold date drives the newest log line'
    $sn = Invoke-Audit @('-Folder', $sd, '-StubWords', '0')
    Assert-NoLine $sn '^structure:' 'an empty -StatusHeading turns the status check off'
    $se = Invoke-Audit @('-Folder', $sd, '-StubWords', '0', '-StatusHeading', 'Stand')
    Assert-Line $se "structure: Mei -- 'Stand' carries no date" 'a Dutch month name is not read with the default English names'
    $sm = Invoke-Audit @('-Folder', $sd, '-MonthName', 'a,b,c,d,e,f,g,h,i,j,k')
    Assert-True ($sm.Code -eq 1) '-MonthName with eleven names is refused' ($sm.Lines -join ' | ')
    Assert-Line $sm '[REFUSED] -MonthName needs twelve names, January to December, got 11 -- nothing was read.' 'the refusal names the count'

    # The callout + bold trail line also ages a waiting status.
    Write-Fixture $sd 'Waits.md' "---`nStatus: Waiting`n---`n## Log`n> - **2026-11-01 10:03** ``Actie```n"
    $sw = Invoke-Audit @('-Folder', $sd, '-StubWords', '0', '-WaitingStatus', 'Waiting', '-StaleDays', '1', '-Today', '2026-12-10')
    Assert-Line $sw "dated: Waits -- status 'Waiting' unchanged for 39 days (newest trail line 2026-11-01)" 'a callout trail line with a bold date ages the waiting status'
    Remove-Item -LiteralPath $st, $sd -Recurse -Force
    & cmd /c rmdir "$(Join-Path $edge 'linked')" | Out-Null
    Remove-Item -LiteralPath $edge, $outside -Recurse -Force
    # Refusals.
    $rel = Invoke-Audit @('-Folder', 'relative\path')
    Assert-True ($rel.Code -eq 1 -and ($rel.Lines -join ' ') -match 'REFUSED.*absolute') 'a relative folder is refused' ($rel.Lines -join ' | ')
    $none = Invoke-Audit @('-Folder', (Join-Path $tmp 'nope'))
    Assert-True ($none.Code -eq 1 -and ($none.Lines -join ' ') -match 'REFUSED.*no folder') 'a missing folder is refused' ($none.Lines -join ' | ')

    # The script is read-only: nothing in the fixture changed.
    $after = @(Get-ChildItem -LiteralPath $tmp -Recurse -File -Force).Count
    Assert-True ($after -eq 12) 'the audit writes nothing' ("files now: $after")
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "dossier-audit: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
