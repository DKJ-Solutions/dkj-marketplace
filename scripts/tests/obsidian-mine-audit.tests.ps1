<#
.SYNOPSIS
    Tests for the lifehub obsidian-mine-audit checking script (#5333).

.DESCRIPTION
    Builds a small fixture vault with an own-life folder and a Wiki folder: one chapter that meets every
    rule, and pages that each break one rule, then asserts the exact finding lines in the three modes
    (-Name, -Path, -Folder), the exit codes, the refusals, and that nothing is written.

    Dependency-free (no Pester), exit 1 on any failure, same style as the rest of the suite.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Audit    = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-lifehub\skills\obsidian-mine-audit\audit-mine.ps1'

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

# A chapter that meets every rule, with a frontmatter and a body that can be varied per fixture.
function New-Chapter {
    param([string]$Name, [string]$Front = "Tension: tension-6`nColour:`n  - `"[[Wiki/Colours/Blue (Colour model)|Blue]]`"", [string]$Lead = '', [string]$Toc = '', [string]$Sections = '', [string]$Tail = '')
    if (-not $Lead) { $Lead = "**$Name** is what the owner keeps safe, as in [[Wiki/Handbook/Savings|savings]]." }
    if (-not $Toc) { $Toc = "> [!abstract]+ Contents`n> - [[#History|History]]`n>   - [[#Start|Start]]`n> - [[#Log|Log]]" }
    if (-not $Sections) { $Sections = "## History`nIt began small.`n`n### Start`nThe first step.`n" }
    if (-not $Tail) { $Tail = "## Log`n- 2026-12-01 x Update x start ([[log/a|log]])`n" }
    return "---`n$Front`n---`n# $Name`n`n$Toc`n`n$Lead`n`n$Sections`n$Tail"
}

$common = @('-Prefix', 'My', '-ReplaceableWord', 'Acme,Rex', '-DateWord', 'December',
    '-NeedNoun', 'Safety:safety|grip,Belonging:bond', '-TocTitle', 'Contents', '-SeeAlsoHeading', 'See also',
    '-WikiFolder', 'Wiki', '-OpenColour', 'Blue,Red,Yellow,Orange', '-SettlingColour', 'Green,Purple',
    '-ForbiddenPair', 'Yellow+Red', '-ColourSuffix', ' (Colour model)')

Write-Host "== obsidian-mine-audit: name, shape, wiki, colour and hint over a fixture vault ==" -ForegroundColor Cyan

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) "mine-audit-$PID-$([guid]::NewGuid().ToString('n'))"
New-Item -ItemType Directory -Path $tmp -Force | Out-Null
try {
    $mine = Join-Path $tmp 'Mine'
    Write-Fixture $tmp 'Wiki/Handbook/Savings.md' "# Savings`n"
    Write-Fixture $tmp 'Wiki/Handbook/Friendship.md' "# Friendship`n"
    Write-Fixture $tmp 'Wiki/Colours/Blue (Colour model).md' "# Blue`n"

    # 1. Clean: every rule met.
    Write-Fixture $mine 'My money safety.md' (New-Chapter 'My money safety')
    # 2. Name: no prefix, a year, a replaceable word, two needs; and a pet with no need.
    Write-Fixture $mine 'Acme safety bond 2026.md' (New-Chapter 'Acme safety bond 2026')
    Write-Fixture $mine 'My Rex.md' (New-Chapter 'My Rex')
    # 3. Shape: h1 differs, lead without the bold name, a contents line missing, no log trail.
    Write-Fixture $mine 'My grip.md' ((New-Chapter 'My grip' -Toc "> [!abstract]+ Contents`n> - [[#History|History]]`n> - [[#See also|See also]]" -Tail "## See also`n- [[My money safety]]`n") -replace '# My grip', '# My Grip' -replace '\*\*My grip\*\*', 'My grip')
    # 4. Shape: no contents callout; a See-also section below the log.
    Write-Fixture $mine 'My bond safety.md' (New-Chapter 'My bond safety' -Toc 'Plain text.' -Tail "## Log`n- 2026-12-01 x`n`n## See also`n- [[My grip]]`n")
    # 5. Wiki: a bare link that resolves in Wiki counts; a link only to a colour article does not.
    Write-Fixture $mine 'My bond.md' (New-Chapter 'My bond' -Lead '**My bond** is about [[Friendship]].')
    Write-Fixture $mine 'My safety.md' (New-Chapter 'My safety' -Lead '**My safety** wears [[Wiki/Colours/Blue (Colour model)|blue]].')
    # 6. Colour: tension without colour; open tension with a settling colour; forbidden pair; unknown colour.
    Write-Fixture $mine 'Colour/My grip safety.md' (New-Chapter 'My grip safety' -Front 'Tension: tension-7')
    Write-Fixture $mine 'Colour/My bond grip.md' (New-Chapter 'My bond grip' -Front "Tension: tension-6`nColour: [Green]")
    Write-Fixture $mine 'Colour/My safety grip.md' (New-Chapter 'My safety grip' -Front "Tension: 5`nColour:`n  - `"[[Wiki/Colours/Yellow (Colour model)]]`"`n  - Red")
    Write-Fixture $mine 'Colour/My calm safety.md' (New-Chapter 'My calm safety' -Front "Tension: tension-2`nColour: Pink")
    # 7. Hint: most paragraphs cite sources.
    $research = "## History`nSleep matters (Walker, 2017).`n`nIt is restorative (Smith et al., 2019).`n`nThe owner sleeps late.`n`n### Start`nAgain (Jones & Lee, 2020).`n"
    Write-Fixture $mine 'My sleep safety.md' (New-Chapter 'My sleep safety' -Sections $research)
    # Never a chapter: rules file, dot-folder, the folder note.
    Write-Fixture $mine '_rules.md' 'x'
    Write-Fixture $mine '.obsidian/x.md' 'x'
    Write-Fixture $mine 'Mine.md' 'x'

    $r = Invoke-Audit (@('-Folder', $mine, '-VaultRoot', $tmp) + $common)
    Assert-True ($r.Code -eq 2) 'a folder with findings exits 2' ("exit " + $r.Code)
    Assert-Line $r "obsidian-mine-audit: 12 page(s) read under '$mine'." 'rules file, dot-folder and folder note are no chapters'
    Assert-NoLine $r '^\w+: My money safety --' 'a chapter that meets every rule has no finding'

    Assert-Line $r "name: Acme safety bond 2026 -- does not start with 'My '" 'a name without the prefix'
    Assert-Line $r 'name: Acme safety bond 2026 -- carries a date (2026): a chapter outlives any one year' 'a year in the name'
    Assert-Line $r 'name: Acme safety bond 2026 -- names something replaceable (Acme): make it a Wiki subject the page links to' 'a replaceable word in the name'
    Assert-Line $r 'name: Acme safety bond 2026 -- names 2 needs (Safety, Belonging): one page per need' 'two needs in one name'
    Assert-Line $r 'name: My Rex -- names something replaceable (Rex): make it a Wiki subject the page links to' 'a pet name is replaceable'
    Assert-Line $r 'name: My Rex -- names no need: add exactly one need noun' 'a name without a need'

    Assert-Line $r "shape: My grip -- h1 'My Grip' is not the file name 'My grip'" 'the h1 must equal the file name'
    Assert-Line $r 'shape: My grip -- the lead does not open with the name in bold (**My grip**)' 'the lead opens with the bold name'
    Assert-Line $r "shape: My grip -- 'Contents' misses Start" 'a heading missing from the contents callout'
    Assert-Line $r "shape: My grip -- has no '## Log' trail: a change to a chapter writes its log" 'a chapter without its log trail'
    Assert-Line $r "shape: My bond safety -- has no 'Contents' callout (> [!abstract]+ Contents) for its 3 sections" 'no contents callout'
    Assert-Line $r "shape: My bond safety -- carries a '## See also' section: a chapter's links stand in the sentence where they play" 'a chapter with a See-also section is a finding (#5392)'
    Assert-Line $r "shape: My grip -- carries a '## See also' section: a chapter's links stand in the sentence where they play" 'and so is one without a log trail'
    Assert-Line $r "shape: My bond safety -- '## Log' is not the last section" 'the log trail closes the page'
    $sub = Join-Path $tmp 'Sub/My calm grip.md'
    Write-Fixture $tmp 'Sub/My calm grip.md' (New-Chapter 'My calm grip' -Toc "> [!abstract]+ Contents`n> - [[#History|History]]`n>   - [[#Zie ook|Zie ook]]`n> - [[#Log|Log]]" -Sections "## History`nIt began small.`n`n### Zie ook`n- [[My bond]]`n")
    $s = Invoke-Audit (@('-Path', $sub, '-VaultRoot', $tmp) + @($common | ForEach-Object { if ($_ -ceq 'See also') { 'See also,Zie ook' } else { $_ } }))
    Assert-Line $s "shape: My calm grip -- carries a '### Zie ook' section: a chapter's links stand in the sentence where they play" 'a deeper level and a second heading name are caught too'
    $s = Invoke-Audit @('-Path', (Join-Path $mine 'My bond safety.md'))
    Assert-NoLine $s 'See also' 'without -SeeAlsoHeading that check is off'

    # The contents callout stands directly under the h1, the lead after it (#5404).
    $old = Join-Path $tmp 'Sub/My old safety.md'
    Write-Fixture $tmp 'Sub/My old safety.md' ("---`nTension: tension-6`n---`n# My old safety`n`n**My old safety** came first.`n`n> [!abstract]+ Contents`n> - [[#History|History]]`n> - [[#Log|Log]]`n`n## History`nx`n`n## Log`n- 2026-12-01 x`n")
    $s = Invoke-Audit (@('-Path', $old) + $common)
    Assert-Line $s "shape: My old safety -- has text between the h1 and the 'Contents' callout; the callout goes directly under the h1, the lead after it" 'a lead above the contents callout is a finding'
    Assert-NoLine $s 'has no lead paragraph|does not open with the name' 'and that text is still judged as the lead'
    $lone = Join-Path $tmp 'Sub/My lone safety.md'
    Write-Fixture $tmp 'Sub/My lone safety.md' ("---`nTension: tension-6`n---`n# My lone safety`n`n**My lone safety** has one section.`n`n## Log`n- 2026-12-01 x`n")
    $s = Invoke-Audit (@('-Path', $lone) + $common)
    Assert-NoLine $s '^shape:' 'a page without contents keeps its lead directly under the h1'
    $bare = Join-Path $tmp 'Sub/My bare safety.md'
    Write-Fixture $tmp 'Sub/My bare safety.md' ("---`nTension: tension-6`n---`n# My bare safety`n`n> [!abstract]+ Contents`n> - [[#History|History]]`n> - [[#Log|Log]]`n`n## History`nx`n`n## Log`n- 2026-12-01 x`n")
    $s = Invoke-Audit (@('-Path', $bare) + $common)
    Assert-Line $s "shape: My bare safety -- has no lead paragraph under the 'Contents' callout" 'a page with only its contents callout has no lead'

    Assert-NoLine $r '^wiki: My bond --' 'a bare link that resolves under Wiki counts'
    Assert-Line $r "wiki: My safety -- links no Wiki subject under 'Wiki'" 'a link to a colour article is no Wiki subject'
    Assert-Line $r 'hint: My safety -- the body links the colour article Wiki/Colours/Blue (Colour model); the colour property already carries it' 'a body link to a colour article is a hint'

    Assert-Line $r 'colour: Colour/My grip safety -- has Tension 7 but no Colour' 'a tension needs a colour'
    Assert-Line $r "colour: Colour/My bond grip -- Tension 6 takes an open colour, not 'Green'" 'an open tension takes an open colour'
    Assert-Line $r "colour: Colour/My safety grip -- 'Yellow' and 'Red' never go together" 'a forbidden pair, read from a link basename without the suffix'
    Assert-NoLine $r "^colour: Colour/My safety grip -- Tension" 'Tension 5 is open (the threshold itself)'
    Assert-Line $r "colour: Colour/My calm safety -- 'Pink' is no colour of the model" 'an unknown colour'

    Assert-Line $r "hint: My sleep safety -- 3 of 5 paragraphs cite sources: likely research that belongs in Wiki, with only the owner's part kept here" 'mostly cited paragraphs are hinted as research'
    Assert-True ([bool]($r.Lines -match '^totals: name \d+, shape \d+, wiki 1, colour 4, spread \d+, hint 2$')) 'the totals line counts every check' (($r.Lines | Select-Object -Last 1))

    # -Path: one page.
    $p = Invoke-Audit (@('-Path', (Join-Path $mine 'My money safety.md'), '-VaultRoot', $tmp) + $common)
    Assert-True ($p.Code -eq 0) 'a clean page exits 0' ($p.Lines -join ' | ')
    Assert-Line $p "obsidian-mine-audit: 1 page read: 'My money safety'." '-Path reads one page'
    $p2 = Invoke-Audit (@('-Path', (Join-Path $mine 'Colour\My bond grip.md')) + $common)
    Assert-True ($p2.Code -eq 2) 'a page with a finding exits 2' ($p2.Lines -join ' | ')
    Assert-Line $p2 "colour: My bond grip -- Tension 6 takes an open colour, not 'Green'" '-Path names the page by its file name'

    # -Name: a proposed name only.
    $n = Invoke-Audit (@('-Name', 'My savings December') + $common)
    Assert-Line $n 'name: My savings December -- carries a date (December): a chapter outlives any one year' 'a month word dates a name'
    Assert-Line $n 'name: My savings December -- names no need: add exactly one need noun' 'a proposed name is checked for a need'
    $ok = Invoke-Audit (@('-Name', 'My moneysafety') + $common)
    Assert-True ($ok.Code -eq 0) 'a need noun inside a compound word counts' ($ok.Lines -join ' | ')

    # Without settings, only the built-in checks speak (a year in a name, h1, lead, the default log heading).
    $q = Invoke-Audit @('-Folder', $mine, '-CitationShare', '0')
    Assert-NoLine $q '^(wiki|colour|hint):|^name: .*(start with|replaceable|need)' 'prefix, replaceable words, needs, wiki, colour and hint are off without their settings'
    Assert-Line $q 'name: Acme safety bond 2026 -- carries a date (2026): a chapter outlives any one year' 'a year in a name is always a date'

    # Refusals.
    $rel = Invoke-Audit @('-Folder', 'relative\Mine')
    Assert-True ($rel.Code -eq 1 -and ($rel.Lines -join ' ') -match 'REFUSED.*absolute') 'a relative folder is refused' ($rel.Lines -join ' | ')
    $none = Invoke-Audit @('-Path', (Join-Path $mine 'nope.md'))
    Assert-True ($none.Code -eq 1 -and ($none.Lines -join ' ') -match 'REFUSED.*no page') 'a missing page is refused' ($none.Lines -join ' | ')
    $bad = Invoke-Audit @('-Name', 'My x', '-NeedNoun', 'nocolon')
    Assert-True ($bad.Code -eq 1 -and ($bad.Lines -join ' ') -match 'REFUSED.*NeedNoun') 'a malformed need entry is refused' ($bad.Lines -join ' | ')

    # The script is read-only: nothing in the fixture changed.
    $after = @(Get-ChildItem -LiteralPath $tmp -Recurse -File -Force).Count
    Assert-True ($after -eq 22) 'the audit writes nothing' ("files now: $after")
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "== obsidian-mine-audit: the tension spread and the -Raise plan (#5352) ==" -ForegroundColor Cyan

$dot = [string][char]0x00B7
# A bare chapter: a Tension (none when empty), a log trail with one line per date (in the order given), and a
# dated line in another section that no trail reader may count.
function Add-Page {
    param([string]$Dir, [string]$Name, [string]$Tension = '', [string[]]$Dates = @(), [string]$Key = 'Tension')
    $front = if ($Tension) { "$Key`: $Tension`n" } else { '' }
    $trail = ($Dates | ForEach-Object { "- $_ $dot Update $dot x ([[log/a|log]])`n" }) -join ''
    Write-Fixture $Dir "$Name.md" "---`n$front---`n# $Name`n`n## History`n- 2030-01-01 not a trail line`n`n## Log`n$trail"
}
function Add-Fillers {
    param([string]$Dir, [int]$Count, [string]$Tension = 'tension-1')
    for ($i = 1; $i -le $Count; $i++) { Add-Page $Dir ('fill{0:d2}' -f $i) $Tension @('2026-01-01') }
}
function Invoke-Raise {
    param([string]$Dir, [string]$Page, [string[]]$More = @())
    return (Invoke-Audit (@('-Raise', (Join-Path $Dir "$Page.md"), '-Folder', $Dir) + $More))
}

$tmp2 = Join-Path ([System.IO.Path]::GetTempPath()) "mine-spread-$PID-$([guid]::NewGuid().ToString('n'))"
New-Item -ItemType Directory -Path $tmp2 -Force | Out-Null
try {
    $spreadArgs = @('-CitationShare', '0')

    # The cap arithmetic: at most ceil(N/8) per level 2..8, and level 1 has no cap.
    $c9 = Join-Path $tmp2 'cap9'; Add-Fillers $c9 9 'tension-3'
    $r = Invoke-Audit (@('-Folder', $c9) + $spreadArgs)
    Assert-Line $r 'spread: cap9 -- tension-3 holds 9 pages, at most 2' '9 pages: at most 2 per level'
    Assert-True ($r.Code -eq 2) 'a spread finding exits 2' ("exit " + $r.Code)
    $c8 = Join-Path $tmp2 'cap8'; Add-Fillers $c8 8 'tension-4'
    Assert-Line (Invoke-Audit (@('-Folder', $c8) + $spreadArgs)) 'spread: cap8 -- tension-4 holds 8 pages, at most 1' '8 pages: at most 1 per level'
    $c17 = Join-Path $tmp2 'cap17'; Add-Fillers $c17 9 '5'; for ($i = 1; $i -le 8; $i++) { Add-Page $c17 "low$i" 'tension-1' @('2026-01-01') }
    $r = Invoke-Audit (@('-Folder', $c17) + $spreadArgs)
    Assert-Line $r 'spread: cap17 -- tension-5 holds 9 pages, at most 3' '17 pages: at most 3 per level, a plain number is read'
    Assert-NoLine $r '^spread: cap17 -- tension-1 ' 'level 1 has no cap'
    $c1 = Join-Path $tmp2 'cap1'; Add-Fillers $c1 12 'tension-1'
    Assert-NoLine (Invoke-Audit (@('-Folder', $c1) + $spreadArgs)) '^spread:' 'twelve pages at level 1 are no finding: it absorbs the rest'
    $even = Join-Path $tmp2 'even'
    foreach ($lv in 1..8) { Add-Page $even "e${lv}a" "tension-$lv" @('2026-01-01'); Add-Page $even "e${lv}b" "tension-$lv" @('2026-01-01') }
    Assert-NoLine (Invoke-Audit (@('-Folder', $even) + $spreadArgs)) '^spread:' 'a level holding exactly the cap is no finding'
    Add-Page $even 'off' 'tension-9' @('2026-01-01'); Add-Page $even 'bare' '' @()
    Assert-NoLine (Invoke-Audit (@('-Folder', $even) + $spreadArgs)) '^spread:' 'pages off the scale are not counted'

    # A raise into a level that is not full: one set line, no cascade, no colour line (6 -> 8, both open).
    $a = Join-Path $tmp2 'nonfull'
    Add-Page $a 'p8a' 'tension-8' @('2026-12-10'); Add-Page $a 'r' '6' @('2026-12-20'); Add-Fillers $a 14
    $r = Invoke-Raise $a 'r'
    Assert-True ($r.Code -eq 0) 'a raise plan exits 0' ($r.Lines -join ' | ')
    Assert-Line $r 'set: r -- tension-6 -> tension-8' 'the raised page goes to the top'
    Assert-True (@($r.Lines | Where-Object { $_ -like 'set:*' }).Count -eq 1) 'a non-full level cascades nothing' ($r.Lines -join ' | ')
    Assert-NoLine $r '^colour:' '6 to 8 crosses no threshold'
    Assert-Line $r 'totals: set 1, colour 0' 'the raise totals line'
    $r = Invoke-Raise $a 'r' @('-OpenThreshold', '7')
    Assert-Line $r 'colour: r -- crosses up past tension-7: the owner picks an open colour' '-OpenThreshold moves the crossing'

    # A raise into a full level: two levels cascade, the oldest newest-trail-line drops each time; a page with
    # no trail drops first; an out-of-order trail is read by its maximum date; a dated line outside the log
    # section is no trail line. Cap is 2 (16 pages).
    $b = Join-Path $tmp2 'cascade'
    Add-Page $b 'p8a' 'tension-8' @('2026-12-10'); Add-Page $b 'p8b' 'tension-8' @('2026-12-01')
    Add-Page $b 'p7a' 'tension-7' @('2026-11-01', '2026-11-20'); Add-Page $b 'p7b' 'tension-7' @()
    Add-Page $b 'r' 'tension-1' @('2026-12-20'); Add-Fillers $b 11
    $r = Invoke-Raise $b 'r'
    Assert-Line $r 'set: r -- tension-1 -> tension-8' 'cascade: the raised page first'
    Assert-Line $r 'set: p8b -- tension-8 -> tension-7' 'cascade: the oldest trail at level 8 drops'
    Assert-Line $r 'set: p7b -- tension-7 -> tension-6' 'cascade: a page with no trail drops first, the one that just entered stays'
    Assert-True (@($r.Lines | Where-Object { $_ -like 'set:*' }).Count -eq 3) 'the cascade stops at a level that fits' ($r.Lines -join ' | ')
    Assert-Line $r 'colour: r -- crosses up past tension-5: the owner picks an open colour' 'rising past the threshold asks for an open colour'
    Assert-Line $r 'totals: set 3, colour 1' 'the cascade totals line'

    Assert-NoLine $r '^undated:' 'a page with no trail lines at all is no unread date'

    # #5500: a trail in a callout with a bold date is read. By name p8a would drop; by date p8b does.
    $q = Join-Path $tmp2 'callout'
    foreach ($pg in @(@('p8a', '2026-12-30'), @('p8b', '2026-12-21'))) {
        Write-Fixture $q "$($pg[0]).md" "---`nTension: tension-8`n---`n# $($pg[0])`n`n## Log`n> [!note]- Trail`n> - **2026-12-01 09:00** ``Actie`` [[log/a|x]]`n> - **$($pg[1]) 19:38** ``Actie`` [[log/b|y]]`n"
    }
    Add-Page $q 'r' 'tension-1' @('2026-12-31'); Add-Fillers $q 13
    $r = Invoke-Raise $q 'r'
    Assert-Line $r 'set: p8b -- tension-8 -> tension-7' 'a bold date in a callout is read: the oldest trail drops, not the first name'
    Assert-NoLine $r '^undated:' 'a readable callout trail is not reported as undated'

    # #5500: a trail whose dates are in a shape the script does not read says so, and the plan still prints.
    $u = Join-Path $tmp2 'undated'
    Add-Page $u 'p8a' 'tension-8' @('30-12-2026'); Add-Page $u 'p8b' 'tension-8' @('2026-12-21')
    Add-Page $u 'r' 'tension-1' @('2026-12-31'); Add-Fillers $u 13
    $r = Invoke-Raise $u 'r'
    Assert-Line $r 'undated: 1 page(s) have trail lines but no date that could be read, so they count as oldest: p8a' 'an unread date format is visible'
    Assert-True ($r.Code -eq 0) 'an undated line does not change the exit code' ("exit " + $r.Code)

    # A tie on the newest trail line breaks on the name, ordinally.
    $t = Join-Path $tmp2 'tie'
    Add-Page $t 'p8zeta' 'tension-8' @('2026-12-01'); Add-Page $t 'p8alpha' 'tension-8' @('2026-12-01')
    Add-Page $t 'r' 'tension-2' @('2026-12-20'); Add-Fillers $t 13
    $r = Invoke-Raise $t 'r'
    Assert-Line $r 'set: p8alpha -- tension-8 -> tension-7' 'a tie breaks on the file name'

    # The whole chain down to level 1, a crossing both ways, and a page with no Tension rising from below.
    $e = Join-Path $tmp2 'chain'
    foreach ($lv in 2..8) { Add-Page $e "p${lv}a" "tension-$lv" @('2026-01-10'); Add-Page $e "p${lv}b" "tension-$lv" @('2026-02-10') }
    Add-Page $e 'r' 'tension-1' @('2026-12-20'); Add-Page $e 'fill' 'tension-1' @('2026-01-01')
    $r = Invoke-Raise $e 'r'
    $sets = @($r.Lines | Where-Object { $_ -like 'set:*' })
    Assert-True ($sets.Count -eq 8) 'a full chain sets the raised page and seven drops' ($r.Lines -join ' | ')
    Assert-Line $r 'set: p5a -- tension-5 -> tension-4' 'cascade order: level 5 drops to 4'
    Assert-Line $r 'set: p2a -- tension-2 -> tension-1' 'the cascade ends at level 1, which has no cap'
    Assert-True ($sets[-1] -eq 'set: p2a -- tension-2 -> tension-1') 'set lines come in cascade order' ($sets -join ' | ')
    Assert-Line $r 'colour: r -- crosses up past tension-5: the owner picks an open colour' 'a rising page needs an open colour'
    Assert-Line $r 'colour: p5a -- crosses down past tension-5: the owner picks a settling colour' 'a falling page needs a settling colour'
    Assert-Line $r 'totals: set 8, colour 2' 'the chain totals line'
    $nt = Join-Path $tmp2 'notension'
    Add-Page $nt 'r' '' @('2026-12-20'); Add-Page $nt 'other' 'tension-3' @('2026-12-01')
    $r = Invoke-Raise $nt 'r'
    Assert-Line $r 'set: r -- none -> tension-8' 'a page with no Tension is set from none'
    Assert-Line $r 'colour: r -- crosses up past tension-5: the owner picks an open colour' 'a page with no Tension counts as rising from below'

    # Already at the top: its own state, nothing cascades.
    $r = Invoke-Raise $b 'p8a'
    Assert-Line $r 'set: p8a -- already at tension-8: nothing changes, nothing cascades' 'a page already at the top changes nothing'
    Assert-True ($r.Code -eq 0 -and (@($r.Lines | Where-Object { $_ -like 'set:*' }).Count -eq 1)) 'no cascade from the top' ($r.Lines -join ' | ')

    # -TensionProperty is honoured.
    $k = Join-Path $tmp2 'key'
    Add-Page $k 'a' '3' @('2026-12-01') 'Spanning'; Add-Page $k 'b' '2' @('2026-12-02') 'Spanning'
    $r = Invoke-Raise $k 'b' @('-TensionProperty', 'Spanning')
    Assert-Line $r 'set: b -- tension-2 -> tension-8' 'the tension key is the setting'

    # Refusals: a relative path, a missing page or folder, a page that is no chapter of the folder.
    Write-Fixture $tmp2 'outside.md' "---`nTension: 3`n---`n# outside`n"
    $x = Invoke-Audit @('-Raise', 'rel\r.md', '-Folder', $b)
    Assert-True ($x.Code -eq 1 -and ($x.Lines -join ' ') -match 'REFUSED.*-Raise.*absolute') 'a relative page is refused' ($x.Lines -join ' | ')
    $x = Invoke-Audit @('-Raise', (Join-Path $b 'r.md'), '-Folder', 'rel\dir')
    Assert-True ($x.Code -eq 1 -and ($x.Lines -join ' ') -match 'REFUSED.*-Folder.*absolute') 'a relative folder is refused with -Raise' ($x.Lines -join ' | ')
    $x = Invoke-Audit @('-Raise', (Join-Path $b 'nope.md'), '-Folder', $b)
    Assert-True ($x.Code -eq 1 -and ($x.Lines -join ' ') -match 'REFUSED.*no page') 'a missing page is refused with -Raise' ($x.Lines -join ' | ')
    $x = Invoke-Audit @('-Raise', (Join-Path $b 'r.md'), '-Folder', (Join-Path $tmp2 'nodir'))
    Assert-True ($x.Code -eq 1 -and ($x.Lines -join ' ') -match 'REFUSED.*no folder') 'a missing folder is refused with -Raise' ($x.Lines -join ' | ')
    $x = Invoke-Audit @('-Raise', (Join-Path $tmp2 'outside.md'), '-Folder', $b)
    Assert-True ($x.Code -eq 1 -and ($x.Lines -join ' ') -match 'REFUSED.*no chapter page under') 'a page outside the folder is refused' ($x.Lines -join ' | ')

    # Report-only: the raise plan wrote nothing.
    $before = @(Get-ChildItem -LiteralPath $b -File | Where-Object { (Get-Content -LiteralPath $_.FullName -Raw) -match 'Tension: tension-8' }).Count
    Assert-True ($before -eq 2) 'the raise plan writes no page' ("pages at tension-8 in the fixture: $before")
} finally {
    Remove-Item -LiteralPath $tmp2 -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "== obsidian-mine-audit: the split colour properties (#5368) ==" -ForegroundColor Cyan

$tmp3 = Join-Path ([System.IO.Path]::GetTempPath()) "mine-split-$PID-$([guid]::NewGuid().ToString('n'))"
New-Item -ItemType Directory -Path $tmp3 -Force | Out-Null
try {
    # Equal-length lists: the mirror is paired by position (Blue<->Green, Red<->Purple, ...).
    $splitArgs = @('-CitationShare', '0', '-OpenColour', 'Blue,Red,Yellow,Orange', '-SettlingColour', 'Green,Purple,Cyan,Magenta',
        '-OpenColourProperty', 'Colour (tense)', '-SettlingColourProperty', 'Colour (calm)', '-ForbiddenPair', 'Yellow+Red')
    function Test-Split {
        param([string]$Name, [string]$Front)
        Write-Fixture $tmp3 "$Name.md" "---`n$Front`n---`n# $Name`n"
        return (Invoke-Audit (@('-Path', (Join-Path $tmp3 "$Name.md")) + $splitArgs))
    }
    $r = Test-Split 'resting-no-open' "Tension: tension-2"
    Assert-Line $r 'colour: resting-no-open -- has Tension 2 but no Colour (tense)' 'split: a resting page still needs its open colour'
    $r = Test-Split 'settling-in-open' "Tension: tension-2`nColour (tense): Green`nColour (calm): Green"
    Assert-Line $r "colour: settling-in-open -- 'Green' is a settling colour in Colour (tense), which holds the open colour" 'split: a settling colour in the open property'
    $r = Test-Split 'wrong-mirror' "Tension: tension-7`nColour (tense): Red`nColour (calm): Green"
    Assert-Line $r "colour: wrong-mirror -- Colour (calm) is not the mirror of Colour (tense): expected 'Purple'" 'split: a wrong mirror names the expected value'
    $r = Test-Split 'no-mirror' "Tension: tension-3`nColour (tense): Yellow"
    Assert-Line $r "colour: no-mirror -- Colour (calm) is not the mirror of Colour (tense): expected 'Cyan'" 'split: a missing mirror is a finding'
    $r = Test-Split 'hot-ok' "Tension: tension-7`nColour (tense): Blue`nColour (calm): Green"
    Assert-NoLine $r '^colour:' 'split: the right mirror on a tense page passes'
    $r = Test-Split 'rest-ok' "Tension: tension-2`nColour (tense): Orange`nColour (calm): Magenta"
    Assert-NoLine $r '^colour:' 'split: a resting page with its open colour and the mirror passes'
    $r = Test-Split 'unknown' "Tension: tension-6`nColour (tense): Blue`nColour (calm): Pink"
    Assert-Line $r "colour: unknown -- 'Pink' is no colour of the model" 'split: unknown colours are checked in the settling property too'
    $r = Test-Split 'pair' "Tension: tension-6`nColour (tense):`n  - Yellow`n  - Red`nColour (calm):`n  - Cyan`n  - Purple"
    Assert-Line $r "colour: pair -- 'Yellow' and 'Red' never go together" 'split: a forbidden pair is checked over the open colours'
} finally {
    Remove-Item -LiteralPath $tmp3 -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "obsidian-mine-audit: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
