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
}
finally {
    foreach ($m in $made) { Remove-Item -LiteralPath $m -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ""
Write-Host "vault-move: $($script:pass) passed, $($script:fail) failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
