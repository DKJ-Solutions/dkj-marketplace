<#
.SYNOPSIS
    Tests for migrate-team-family.ps1 (the sync-roster skill): moving a consumer from the team family's
    old name 'dkj-subagents' to 'dkj-specialists' (#4618 step 3).

.DESCRIPTION
    What is pinned: a dry run changes nothing and still answers for the result; -Apply moves the seam
    folder, rewrites the enabledPlugins keys, the '@'-imports and the quoted names, keeps a comment in
    repo-config as written (#3885), prints the install lines only for plugins enabled true, and a second
    run has nothing to do. Refused: both '.dkj/' names present, and a settings file naming the old and the
    new key of one plugin. A dead import after -Apply is named and fails the run, because Claude Code
    skips one silently.

    Dependency-free, same style as move-seam.tests.ps1. The script runs in place against temp git repos
    through -ConsumerPathOverride and -HomeOverride, so neither a copy nor the machine's home is involved.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Script = Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-developers\skills\sync-roster\migrate-team-family.ps1'

$script:pass = 0
$script:fail = 0
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}

. (Join-Path $RepoRoot 'scripts\lib\native-capture-lib.ps1')

function Invoke-Git {
    param([string]$Root, [string[]]$GitArgs)
    $res = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Root, '-c', 'core.autocrlf=false') + $GitArgs)
    if ($res.ExitCode -ne 0) { throw "git $($GitArgs -join ' ') failed: $($res.Output | Out-String)" }
    return @($res.Output)
}

function Invoke-Migrate {
    param([string]$Root, [string]$HomeDir, [switch]$Apply)
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-ConsumerPathOverride', $Root, '-HomeOverride', $HomeDir)
    if ($Apply) { $a += '-Apply' }
    $res = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a
    return [pscustomobject]@{ Code = $res.ExitCode; Out = ($res.Output | Out-String) }
}

$Fixture = Join-Path ([System.IO.Path]::GetTempPath()) "migrate-team-family-test-$PID-$([guid]::NewGuid().ToString('n'))"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
function Set-Text { param([string]$Path, [string]$Text) $d = Split-Path -Parent $Path; if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }; [System.IO.File]::WriteAllText($Path, $Text, $Utf8NoBom) }
function Get-Text { param([string]$Path) return [System.IO.File]::ReadAllText($Path) }

$PersonaRel = '.claude/plugins/marketplaces/dkj-marketplace/plugins/{0}/{0}-alpha/personas/specialist-01-01-persona.md'

function New-Home {
    <# A home folder whose marketplace clone holds the persona under the NEW name (a refreshed clone). #>
    param([string]$Name, [switch]$Stale)
    $h = Join-Path $Fixture "$Name-home"
    $fam = if ($Stale) { 'dkj-nothing' } else { 'dkj-specialists' }
    Set-Text (Join-Path $h (($PersonaRel -f $fam) -replace '/', '\')) "# Chris`n"
    return $h
}

function New-LegacyConsumer {
    param([string]$Name)
    $root = Join-Path $Fixture $Name
    Set-Text (Join-Path $root 'CLAUDE.md') "# CLAUDE.md`n`n@.dkj/dkj-subagents/SPECIALISTS.md`n`nProse about dkj-subagents stays prose.`n"
    Set-Text (Join-Path $root '.dkj\dkj-subagents\SPECIALISTS.md') ("# Roster`n`n@~/" + ($PersonaRel -f 'dkj-subagents') + "`n`n@lenses/specialist-01-01-lens.md`n`nAgent: dkj-subagents-alpha:rebecca`n")
    Set-Text (Join-Path $root '.dkj\dkj-subagents\lenses\specialist-01-01-lens.md') "# Chris lens`n`nRun /dkj-subagents-developers:sync-roster.`n"
    Set-Text (Join-Path $root '.claude\settings.json') "{`n  `"enabledPlugins`": {`n    `"dkj-subagents-alpha@dkj-marketplace`": true,`n    `"dkj-subagents-developers@dkj-marketplace`": true,`n    `"dkj-subagents-lifehub@dkj-marketplace`": false,`n    `"dkj-repo-workflow@dkj-marketplace`": true`n  }`n}`n"
    Set-Text (Join-Path $root 'docs\notes.md') "[lens](../.dkj/dkj-subagents/lenses/specialist-01-01-lens.md)`n"
    Set-Text (Join-Path $root 'scripts\repo-config.ps1') "# Get-RosterPath was '.dkj/dkj-subagents/SPECIALISTS.md' until #4618`nfunction Get-RosterPath { return '.dkj/dkj-subagents/SPECIALISTS.md' }`n"
    Invoke-Git $root @('init', '-q') | Out-Null
    Invoke-Git $root @('-c', 'user.email=t@t', '-c', 'user.name=t', 'add', '-A') | Out-Null
    Invoke-Git $root @('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'init') | Out-Null
    return $root
}

try {
    Write-Host "a legacy consumer -- dry run" -ForegroundColor Cyan
    $root = New-LegacyConsumer 'legacy'
    $home_ = New-Home 'legacy'
    $before = Get-Text (Join-Path $root '.claude\settings.json')
    $r = Invoke-Migrate $root $home_
    Assert-True ($r.Code -eq 0) 'dry run: exit 0'
    Assert-True ($r.Out -match 'DRY RUN') 'dry run: says so'
    Assert-True (Test-Path -LiteralPath (Join-Path $root '.dkj\dkj-subagents')) 'dry run: the seam has not moved'
    Assert-True ((Get-Text (Join-Path $root '.claude\settings.json')) -eq $before) 'dry run: settings.json is untouched'
    Assert-True ($r.Out -match '\[move\]\s+\.dkj/dkj-subagents/ -> \.dkj/dkj-specialists/') 'dry run: names the folder move'
    Assert-True ($r.Out -match "every '@'-import .* resolves") 'dry run: the imports resolve as they will read after the move'
    Assert-True ($r.Out -match '\[repoint\]\s+docs/notes\.md: 1 link') 'dry run: names the link from outside the seam into it (#4643)'

    Write-Host "a legacy consumer -- -Apply" -ForegroundColor Cyan
    $r = Invoke-Migrate $root $home_ -Apply
    Assert-True ($r.Code -eq 0) "apply: exit 0`n$($r.Out)"
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $root '.dkj\dkj-subagents'))) 'apply: the old seam folder is gone'
    Assert-True (Test-Path -LiteralPath (Join-Path $root '.dkj\dkj-specialists\lenses\specialist-01-01-lens.md')) 'apply: the seam sits under the new name, lenses included'
    $status = (Invoke-Git $root @('status', '--porcelain')) -join "`n"
    Assert-True ($status -match 'R.\s\.dkj/dkj-subagents/SPECIALISTS\.md -> \.dkj/dkj-specialists/SPECIALISTS\.md') 'apply: the move is a git rename, so history follows'
    $md = Get-Text (Join-Path $root 'CLAUDE.md')
    Assert-True ($md.Contains("`n@.dkj/dkj-specialists/SPECIALISTS.md`n")) 'apply: CLAUDE.md imports the new seam'
    Assert-True ((Get-Text (Join-Path $root 'docs\notes.md')) -eq "[lens](../.dkj/dkj-specialists/lenses/specialist-01-01-lens.md)`n") 'apply: a link from outside the seam into it names the new folder (#4643)'
    $settings = Get-Text (Join-Path $root '.claude\settings.json')
    Assert-True ($settings.Contains('"dkj-specialists-alpha@dkj-marketplace": true') -and $settings.Contains('"dkj-specialists-lifehub@dkj-marketplace": false')) 'apply: every enabledPlugins key is renamed, its value kept'
    Assert-True (-not $settings.Contains('dkj-subagents')) 'apply: settings.json names no old key'
    $null = $settings | ConvertFrom-Json
    $roster = Get-Text (Join-Path $root '.dkj\dkj-specialists\SPECIALISTS.md')
    Assert-True ($roster.Contains('@~/' + ($PersonaRel -f 'dkj-specialists'))) 'apply: the absolute Chris import names the new plugin'
    Assert-True ($roster.Contains('dkj-specialists-alpha:rebecca')) 'apply: a quoted agent name is renamed'
    Assert-True ((Get-Text (Join-Path $root '.dkj\dkj-specialists\lenses\specialist-01-01-lens.md')).Contains('/dkj-specialists-developers:sync-roster')) 'apply: a quoted skill name in a lens is renamed'
    $cfg = Get-Text (Join-Path $root 'scripts\repo-config.ps1')
    Assert-True ($cfg.Contains("return '.dkj/dkj-specialists/SPECIALISTS.md'")) 'apply: the repo-config code line is repointed'
    Assert-True ($cfg.Contains("# Get-RosterPath was '.dkj/dkj-subagents/SPECIALISTS.md' until #4618")) 'apply: the repo-config comment keeps the old value (#3885)'
    Assert-True ($r.Out.Contains('claude plugin install dkj-specialists-alpha@dkj-marketplace --scope project') -and $r.Out.Contains('claude plugin install dkj-specialists-developers@dkj-marketplace --scope project')) 'apply: install lines for every plugin enabled true'
    Assert-True (-not $r.Out.Contains('install dkj-specialists-lifehub')) 'apply: no install line for a plugin set to false'
    Assert-True ($r.Out.Contains('claude plugin uninstall dkj-subagents-alpha@dkj-marketplace --scope project')) 'apply: and the uninstall of the old plugin'

    Write-Host "a second run -- nothing to do" -ForegroundColor Cyan
    $r = Invoke-Migrate $root $home_ -Apply
    Assert-True ($r.Code -eq 0) 'rerun: exit 0'
    Assert-True ($r.Out -match 'nothing to migrate') 'rerun: nothing to migrate'

    Write-Host "refusals" -ForegroundColor Cyan
    $both = New-LegacyConsumer 'both'
    New-Item -ItemType Directory -Force -Path (Join-Path $both '.dkj\dkj-specialists') | Out-Null
    $r = Invoke-Migrate $both (New-Home 'both') -Apply
    Assert-True ($r.Code -eq 1 -and $r.Out -match '\[REFUSED\]\s+both \.dkj/dkj-subagents/ and \.dkj/dkj-specialists/') 'both .dkj/ names: refused, exit 1'
    Assert-True (Test-Path -LiteralPath (Join-Path $both '.dkj\dkj-subagents\SPECIALISTS.md')) 'both .dkj/ names: the old folder is left where it is'
    Assert-True ((Get-Text (Join-Path $both '.claude\settings.json')).Contains('dkj-subagents-alpha@')) 'both .dkj/ names: nothing else is written either'

    $clash = New-LegacyConsumer 'clash'
    $s = Get-Text (Join-Path $clash '.claude\settings.json')
    Set-Text (Join-Path $clash '.claude\settings.json') ($s.Replace('"dkj-repo-workflow@dkj-marketplace": true', "`"dkj-repo-workflow@dkj-marketplace`": true,`n    `"dkj-specialists-alpha@dkj-marketplace`": true"))
    $before = Get-Text (Join-Path $clash '.claude\settings.json')
    $r = Invoke-Migrate $clash (New-Home 'clash') -Apply
    Assert-True ($r.Code -eq 1 -and $r.Out -match 'names both the old and the new key for: dkj-subagents-alpha@dkj-marketplace') 'old and new key side by side: refused, exit 1'
    Assert-True ((Get-Text (Join-Path $clash '.claude\settings.json')) -eq $before) 'old and new key side by side: settings.json is not given a duplicate key'
    Assert-True ((Test-Path -LiteralPath (Join-Path $clash '.dkj\dkj-subagents\SPECIALISTS.md')) -and (Get-Text (Join-Path $clash 'CLAUDE.md')).Contains('@.dkj/dkj-subagents/')) 'old and new key side by side: nothing else is written either (refused before step 1)'

    Write-Host "a dead import after -Apply" -ForegroundColor Cyan
    $deadRoot = New-LegacyConsumer 'dead'
    $r = Invoke-Migrate $deadRoot (New-Home 'dead' -Stale) -Apply
    Assert-True ($r.Code -eq 1) 'stale clone: exit 1'
    Assert-True ($r.Out -match '\[DEAD\]\s+@~/\.claude/plugins/marketplaces/dkj-marketplace/plugins/dkj-specialists/' -and $r.Out.Contains('claude plugin marketplace update dkj-marketplace')) 'stale clone: the dead import is named, with the refresh'

    Write-Host "a pre-#4607 seam" -ForegroundColor Cyan
    $pre = Join-Path $Fixture 'pre'
    Set-Text (Join-Path $pre '.claude\specialists\SPECIALISTS.md') "# Roster`n"
    Set-Text (Join-Path $pre 'CLAUDE.md') "@.claude/specialists/SPECIALISTS.md`n"
    Set-Text (Join-Path $pre '.claude\settings.json') "{ `"enabledPlugins`": { `"dkj-subagents-alpha@dkj-marketplace`": true } }`n"
    $r = Invoke-Migrate $pre (New-Home 'pre') -Apply
    Assert-True ($r.Code -eq 0) "pre-#4607 seam: exit 0`n$($r.Out)"
    Assert-True (Test-Path -LiteralPath (Join-Path $pre '.dkj\dkj-specialists\SPECIALISTS.md')) 'pre-#4607 seam: move-seam moved it straight to the new name'
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $pre '.claude\specialists'))) 'pre-#4607 seam: and the old folder is gone'
    Assert-True ((Get-Text (Join-Path $pre 'CLAUDE.md')).Contains('@.dkj/dkj-specialists/SPECIALISTS.md')) 'pre-#4607 seam: CLAUDE.md imports the new seam'
    Assert-True ((Get-Text (Join-Path $pre '.claude\settings.json')).Contains('dkj-specialists-alpha@dkj-marketplace')) 'pre-#4607 seam: the other steps still run'

    Write-Host "other scripts naming the old family (#4646)" -ForegroundColor Cyan
    $rv = New-LegacyConsumer 'review'
    $syncText = "param()`n& tool -Plugin 'dkj-subagents-shopify'`n"
    $testText = "`$p = Join-Path `$r '.claude\specialists\'`n"
    Set-Text (Join-Path $rv 'scripts\task\sync-main.ps1') $syncText
    Set-Text (Join-Path $rv 'scripts\tests\seam.tests.ps1') "# header`n$testText"
    Invoke-Git $rv @('-c', 'user.email=t@t', '-c', 'user.name=t', 'add', '-A') | Out-Null
    Invoke-Git $rv @('-c', 'user.email=t@t', '-c', 'user.name=t', 'commit', '-q', '-m', 'scripts') | Out-Null
    Set-Text (Join-Path $rv 'scripts\untracked.ps1') "& tool -Plugin 'dkj-subagents-shopify'`n$testText"
    foreach ($mode in @('dry', 'apply')) {
        $r = if ($mode -eq 'apply') { Invoke-Migrate $rv (New-Home 'review') -Apply } else { Invoke-Migrate $rv (New-Home 'review') }
        Assert-True ($r.Code -eq 0) "review ($mode): exit 0`n$($r.Out)"
        Assert-True ($r.Out -match "\[REVIEW\]\s+scripts/task/sync-main\.ps1:2\s+.*dkj-subagents-shopify") "review ($mode): a quoted old id in a tracked script is listed with file:line"
        Assert-True ($r.Out -match '\[REVIEW\]\s+scripts/tests/seam\.tests\.ps1:2\s') "review ($mode): the backslash .claude\specialists form is listed"
        Assert-True (-not ($r.Out -match 'untracked\.ps1')) "review ($mode): an untracked file is not listed"
        Assert-True (-not ($r.Out -match '\[REVIEW\]\s+scripts/repo-config\.ps1')) "review ($mode): repo-config.ps1 code lines, rewritten, are not listed"
        Assert-True (((Get-Text (Join-Path $rv 'scripts\task\sync-main.ps1')) -eq $syncText) -and ((Get-Text (Join-Path $rv 'scripts\tests\seam.tests.ps1')) -eq "# header`n$testText")) "review ($mode): the listed files are byte-identical"
    }

    Write-Host "a repo with nothing to migrate" -ForegroundColor Cyan
    $none = Join-Path $Fixture 'none'
    Set-Text (Join-Path $none 'CLAUDE.md') "# nothing`n"
    $r = Invoke-Migrate $none (New-Home 'none')
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'nothing to migrate') 'no specialists at all: exit 0, nothing to migrate'
} finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

Write-Host ''
Write-Host "migrate-team-family: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
