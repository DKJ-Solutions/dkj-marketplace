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
    if (-not $Toc) { $Toc = "> [!abstract]+ Contents`n> - [[#History|History]]`n>   - [[#Start|Start]]`n> - [[#See also|See also]]`n> - [[#Log|Log]]" }
    if (-not $Sections) { $Sections = "## History`nIt began small.`n`n### Start`nThe first step.`n" }
    if (-not $Tail) { $Tail = "## See also`n- [[My other bond]]: related`n`n## Log`n- 2026-12-01 x Update x start ([[log/a|log]])`n" }
    return "---`n$Front`n---`n# $Name`n`n$Lead`n`n$Toc`n`n$Sections`n$Tail"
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
    # 4. Shape: no contents callout; See also is not before the log.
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
    Assert-Line $r "shape: My bond safety -- '## See also' and then '## Log' are not the last two sections" 'See also comes before the log, at the end'

    Assert-NoLine $r '^wiki: My bond --' 'a bare link that resolves under Wiki counts'
    Assert-Line $r "wiki: My safety -- links no Wiki subject under 'Wiki'" 'a link to a colour article is no Wiki subject'
    Assert-Line $r 'hint: My safety -- the body links the colour article Wiki/Colours/Blue (Colour model); the colour property already carries it' 'a body link to a colour article is a hint'

    Assert-Line $r 'colour: Colour/My grip safety -- has Tension 7 but no Colour' 'a tension needs a colour'
    Assert-Line $r "colour: Colour/My bond grip -- Tension 6 takes an open colour, not 'Green'" 'an open tension takes an open colour'
    Assert-Line $r "colour: Colour/My safety grip -- 'Yellow' and 'Red' never go together" 'a forbidden pair, read from a link basename without the suffix'
    Assert-NoLine $r "^colour: Colour/My safety grip -- Tension" 'Tension 5 is open (the threshold itself)'
    Assert-Line $r "colour: Colour/My calm safety -- 'Pink' is no colour of the model" 'an unknown colour'

    Assert-Line $r "hint: My sleep safety -- 3 of 5 paragraphs cite sources: likely research that belongs in Wiki, with only the owner's part kept here" 'mostly cited paragraphs are hinted as research'
    Assert-True ([bool]($r.Lines -match '^totals: name \d+, shape \d+, wiki 1, colour 4, hint 2$')) 'the totals line counts every check' (($r.Lines | Select-Object -Last 1))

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
    Assert-True ($after -eq 18) 'the audit writes nothing' ("files now: $after")
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "obsidian-mine-audit: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
