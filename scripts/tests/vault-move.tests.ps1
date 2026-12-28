<#
.SYNOPSIS
    Tests for the lifehub vault-move script (#4763).

.DESCRIPTION
    A move must be a move (no copy left behind) and every wikilink that carried the old path must
    follow it. Temp vault per case; dependency-free (no Pester), exit 1 on any failure.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Mover    = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-lifehub\skills\vault-move\move-note.ps1'

$script:pass = 0
$script:fail = 0
function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
$utf8 = New-Object System.Text.UTF8Encoding($false)
function New-Vault {
    $v = Join-Path ([System.IO.Path]::GetTempPath()) "vault-move-$PID-$([guid]::NewGuid().ToString('n'))"
    New-Item -ItemType Directory -Path $v -Force | Out-Null
    return $v
}
function Write-Note {
    param($Vault, $Rel, $Text)
    $p = Join-Path $Vault ($Rel -replace '/', '\')
    New-Item -ItemType Directory -Path (Split-Path -Parent $p) -Force | Out-Null
    [System.IO.File]::WriteAllText($p, $Text, $utf8)
}
function Read-Note {
    param($Vault, $Rel)
    return [System.IO.File]::ReadAllText((Join-Path $Vault ($Rel -replace '/', '\')))
}
function Test-Note {
    param($Vault, $Rel)
    return (Test-Path -LiteralPath (Join-Path $Vault ($Rel -replace '/', '\')))
}
function Invoke-Mover {
    param([string[]]$MoverArgs)
    # Continue, so a child that throws (stderr through 2>&1) is a failed assert rather than a crashed suite.
    $ErrorActionPreference = 'Continue'
    $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Mover @MoverArgs 2>&1)
    return [pscustomobject]@{ Code = $LASTEXITCODE; Lines = @($out | ForEach-Object { "$_" }) }
}

Write-Host "== vault-move ==" -ForegroundColor Cyan
$made = @()
try {
    # File move, every link form
    $v = New-Vault; $made += $v
    Write-Note $v 'Dossiers/Health.md' "# Health`n"
    $body = "a [[Dossiers/Health]] b [[Dossiers/Health|alias]] c [[Dossiers/Health#Heading]] d [[Dossiers/Health.md]] e ![[Dossiers/Health]] f [[Health]] g [[dossiers/health]]`r`nline2"
    Write-Note $v 'Other/Index.md' $body
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Dossiers/Health.md', '-To', 'Archive/2026/Health.md')
    Assert-Equal 0 $r.Code 'file move exits 0'
    Assert-Equal $true (Test-Note $v 'Archive/2026/Health.md') 'file is at the destination (parent folder created)'
    Assert-Equal $false (Test-Note $v 'Dossiers/Health.md') 'no copy left behind'
    $want = "a [[Archive/2026/Health]] b [[Archive/2026/Health|alias]] c [[Archive/2026/Health#Heading]] d [[Archive/2026/Health.md]] e ![[Archive/2026/Health]] f [[Health]] g [[Archive/2026/Health]]`r`nline2"
    Assert-Equal $want (Read-Note $v 'Other/Index.md') 'all link forms rewritten, bare name untouched, case-insensitive, CRLF kept'
    Assert-Equal $true (@($r.Lines | Where-Object { $_ -like 'rewrote: Other/Index.md (6 link*' }).Count -eq 1) 'prints the rewritten file with its link count'

    # Folder subtree move
    $v = New-Vault; $made += $v
    Write-Note $v 'Dossiers/Car/Car.md' "see [[Dossiers/Car/Insurance]] and [[Dossiers/Car/Car|me]]"
    Write-Note $v 'Dossiers/Car/Insurance.md' "back to [[Dossiers/Car/Car]]"
    Write-Note $v 'Dossiers/Carport.md' "not [[Dossiers/Carport]]"
    Write-Note $v 'Log.md' "[[Dossiers/Car/Insurance#Cost]] ![[Dossiers/Car/Car]]"
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Dossiers/Car', '-To', 'Archive/Car')
    Assert-Equal 0 $r.Code 'folder move exits 0'
    Assert-Equal $false (Test-Note $v 'Dossiers/Car') 'old folder is gone'
    Assert-Equal "see [[Archive/Car/Insurance]] and [[Archive/Car/Car|me]]" (Read-Note $v 'Archive/Car/Car.md') 'links inside the subtree are rewritten'
    Assert-Equal "back to [[Archive/Car/Car]]" (Read-Note $v 'Archive/Car/Insurance.md') 'second file in the subtree rewritten'
    Assert-Equal "[[Archive/Car/Insurance#Cost]] ![[Archive/Car/Car]]" (Read-Note $v 'Log.md') 'outside links get the prefix replaced'
    Assert-Equal "not [[Dossiers/Carport]]" (Read-Note $v 'Dossiers/Carport.md') 'a sibling with the same prefix is not touched'

    # A link inside a table cell carries an escaped pipe (#4812)
    $v = New-Vault; $made += $v
    Write-Note $v 'Area/Old.md' "x"
    Write-Note $v 'Area/Sub/Child.md' "y"
    Write-Note $v 'Table.md' "| a | [[Area/Old\|Alias]] | [[Area/Old.md\|B]] | [[Area/Older\|C]] |"
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Area/Old.md', '-To', 'Area/Branch/Old.md')
    Assert-Equal 0 $r.Code 'table-link move exits 0'
    Assert-Equal "| a | [[Area/Branch/Old\|Alias]] | [[Area/Branch/Old.md\|B]] | [[Area/Older\|C]] |" (Read-Note $v 'Table.md') 'table link with escaped pipe rewritten, the pipe kept, a longer name untouched'
    Write-Note $v 'Table2.md' "| [[Area/Sub/Child\|C]] |"
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Area/Sub', '-To', 'Area/Moved')
    Assert-Equal "| [[Area/Moved/Child\|C]] |" (Read-Note $v 'Table2.md') 'table link under a moved folder rewritten'

    # HTML internal links, the href URL-encoded as written (#4812)
    $v = New-Vault; $made += $v
    Write-Note $v 'Area/Old Name.md' "x"
    $html = '<a class="internal-link" data-href="Area/Old Name" href="Area/Old%20Name">o</a> <a data-href="Area/Old Name#Sec" href="Area/Old Name.md">s</a> <a data-href="Area/Old Name Two" href="Area/Old%20Name%20Two">t</a>'
    Write-Note $v 'Html.md' $html
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Area/Old Name.md', '-To', 'Area/Branch Dir/New Name.md')
    Assert-Equal 0 $r.Code 'html-link move exits 0'
    $wantHtml = '<a class="internal-link" data-href="Area/Branch Dir/New Name" href="Area/Branch%20Dir/New%20Name">o</a> <a data-href="Area/Branch Dir/New Name#Sec" href="Area/Branch Dir/New Name.md">s</a> <a data-href="Area/Old Name Two" href="Area/Old%20Name%20Two">t</a>'
    Assert-Equal $wantHtml (Read-Note $v 'Html.md') 'data-href and href rewritten, encoding kept as written, a longer name untouched'
    Assert-Equal $true (@($r.Lines | Where-Object { $_ -like 'rewrote: Html.md (4 link*' }).Count -eq 1) 'html links are counted'
    Write-Note $v 'Area/Sub Dir/C.md' "c"
    Write-Note $v 'Html2.md' '<a data-href="Area/Sub Dir/C" href="Area/Sub%20Dir/C">c</a>'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Area/Sub Dir', '-To', 'Archive/Sub Dir')
    Assert-Equal '<a data-href="Archive/Sub Dir/C" href="Archive/Sub%20Dir/C">c</a>' (Read-Note $v 'Html2.md') 'html links under a moved folder rewritten'

    # Dry run
    $v = New-Vault; $made += $v
    Write-Note $v 'A/N.md' "x"
    Write-Note $v 'L.md' "[[A/N]]"
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'A/N.md', '-To', 'B/N.md', '-DryRun')
    Assert-Equal 0 $r.Code 'dry run exits 0'
    Assert-Equal $true (Test-Note $v 'A/N.md') 'dry run: source stays'
    Assert-Equal $false (Test-Note $v 'B') 'dry run: no destination folder'
    Assert-Equal '[[A/N]]' (Read-Note $v 'L.md') 'dry run: links unchanged'
    $joined = $r.Lines -join "`n"
    Assert-Equal $true (($joined -match 'dry run') -and ($joined -match '1 link')) 'dry run says so and counts'

    # Refusals
    Write-Note $v 'B2/N.md' "other"
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'A/N.md', '-To', 'B2/N.md')
    Assert-Equal 1 $r.Code 'existing destination is refused'
    Assert-Equal 'other' (Read-Note $v 'B2/N.md') 'existing destination untouched'
    Assert-Equal $true (Test-Note $v 'A/N.md') 'source kept after a refusal'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'A/N.md', '-To', '../outside/N.md')
    Assert-Equal 1 $r.Code 'destination outside the vault is refused'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', '../x.md', '-To', 'Y.md')
    Assert-Equal 1 $r.Code 'source outside the vault is refused'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Missing.md', '-To', 'Y.md')
    Assert-Equal 1 $r.Code 'missing source is refused'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'A', '-To', 'A/Sub')
    Assert-Equal 1 $r.Code 'folder into itself is refused'

    # Non-ASCII, no BOM
    $v = New-Vault; $made += $v
    $name = "Caf$([char]0xE9)"
    $text = "na$([char]0xEF)ve $([char]0x20AC) [[Dossiers/$name]]`n"
    Write-Note $v "Dossiers/$name.md" "body $([char]0xE9)"
    Write-Note $v 'Ref.md' $text
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', "Dossiers/$name.md", '-To', "Archive/$name.md")
    Assert-Equal 0 $r.Code 'non-ASCII move exits 0'
    Assert-Equal "na$([char]0xEF)ve $([char]0x20AC) [[Archive/$name]]`n" (Read-Note $v 'Ref.md') 'non-ASCII body survives, LF kept'
    Assert-Equal "body $([char]0xE9)" (Read-Note $v "Archive/$name.md") 'moved file content intact'
    $bytes = [System.IO.File]::ReadAllBytes((Join-Path $v 'Ref.md'))
    Assert-Equal $false ($bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB) 'no BOM written'

    # A note past MAX_PATH (#5436): Windows PowerShell 5.1 threw in ReadAllText on the scan (so even a
    # -DryRun failed) and in WriteAllText after a folder move, leaving the vault half-moved. The fixture
    # is written through the extended-length form, since the plain path is what cannot be opened.
    $v = New-Vault; $made += $v
    $long = 'Reference ' + ('x' * 200)
    $longRel = "Refs/A/$long.md"
    $longIo = '\\?\' + (Join-Path $v ($longRel -replace '/', '\'))
    [System.IO.Directory]::CreateDirectory('\\?\' + (Join-Path $v 'Refs\A')) | Out-Null
    [System.IO.File]::WriteAllText($longIo, "see [[Refs/A/Short]]`n", $utf8)
    Write-Note $v 'Refs/A/Short.md' "# Short`n"
    Write-Note $v 'Index.md' "[[Refs/A/$long]]`n"
    Assert-Equal $true ((Join-Path $v ($longRel -replace '/', '\')).Length -gt 260) 'the fixture note really is past 260 characters'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Refs', '-To', 'Lib/Refs', '-DryRun')
    Assert-Equal 0 $r.Code 'a dry run reads a note past 260 characters'
    $r = Invoke-Mover @('-VaultRoot', $v, '-From', 'Refs', '-To', 'Lib/Refs')
    Assert-Equal 0 $r.Code "a folder move with a note past 260 characters exits 0 $(@($r.Lines | Where-Object { $_ -match 'Exception' }) -join ' ')"
    Assert-Equal "[[Lib/Refs/A/$long]]`n" (Read-Note $v 'Index.md') 'the link to the long note is rewritten'
    $movedIo = '\\?\' + (Join-Path $v ("Lib/Refs/A/$long.md" -replace '/', '\'))
    $movedText = if ([System.IO.File]::Exists($movedIo)) { [System.IO.File]::ReadAllText($movedIo) } else { '(not at its new path)' }
    Assert-Equal "see [[Lib/Refs/A/Short]]`n" $movedText 'the long note itself is rewritten at its new, longer path'
}
finally {
    # The extended-length form, so a fixture past MAX_PATH is removed too (#5436).
    foreach ($m in $made) { try { [System.IO.Directory]::Delete('\\?\' + $m, $true) } catch { Remove-Item -LiteralPath $m -Recurse -Force -ErrorAction SilentlyContinue } }
}

Write-Host ""
Write-Host "vault-move: $($script:pass) passed, $($script:fail) failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
