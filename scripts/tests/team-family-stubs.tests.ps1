<#
.SYNOPSIS
    Tests for the deprecated dkj-subagents-* stubs of #4618 step 2 -- the plugins that keep the team
    family's OLD names alive for one release, so a consumer that updates before it migrates sees a notice
    instead of silently losing its specialists.

.DESCRIPTION
    What is pinned: every renamed team has a stub under its old name, listed in the marketplace beside the
    real team; a stub carries no agent, skill or script beyond its notice; the notice names the old and the
    new plugin and the migration command; and the core team's stub keeps the one file every consumer
    imports by absolute path, so that import shows the rename rather than resolving to nothing.

    Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Continue'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Teams = @('alpha', 'developers', 'lifehub', 'shopify', 'ecomm')

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Name)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Name" -ForegroundColor Green }
    else            { $script:fail++; Write-Host "  [FAIL] $Name" -ForegroundColor Red }
}

$market = Get-Content -Raw -LiteralPath (Join-Path $RepoRoot '.claude-plugin\marketplace.json') | ConvertFrom-Json
$byName = @{}
foreach ($p in $market.plugins) { $byName[$p.name] = $p }

Write-Host "the stubs -- one per renamed team, beside the real one" -ForegroundColor Cyan
foreach ($t in $Teams) {
    $old = "dkj-subagents-$t"
    $new = "dkj-specialists-$t"
    $stubRoot = Join-Path $RepoRoot "plugins\dkj-subagents\$old"
    Assert-True ($byName.ContainsKey($new) -and $byName[$new].source -eq "./plugins/dkj-specialists/$new") "$new is listed under plugins/dkj-specialists/"
    Assert-True ($byName.ContainsKey($old) -and $byName[$old].source -eq "./plugins/dkj-subagents/$old") "$old is listed as a stub under plugins/dkj-subagents/"
    Assert-True ($byName.ContainsKey($old) -and $byName[$old].description -match '^DEPRECATED' -and $byName[$old].description.Contains($new)) "$old says DEPRECATED and names $new"

    $manifest = Get-Content -Raw -LiteralPath (Join-Path $stubRoot '.claude-plugin\plugin.json') | ConvertFrom-Json
    Assert-True ($manifest.name -eq $old) "$old : plugin.json carries the old name"
    Assert-True (-not ($manifest.PSObject.Properties.Name -contains 'agents')) "$old : plugin.json lists no agents"
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $stubRoot 'skills'))) "$old : ships no skills"
    Assert-True (-not (Test-Path -LiteralPath (Join-Path $stubRoot 'subagents'))) "$old : ships no subagents"
    $real = Get-Content -Raw -LiteralPath (Join-Path $RepoRoot "plugins\dkj-specialists\$new\.claude-plugin\plugin.json") | ConvertFrom-Json
    Assert-True ($manifest.version -eq $real.version) "$old : version in lockstep with $new"

    $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $stubRoot 'hooks\renamed-notice.ps1') 2>&1 | Out-String)
    Assert-True ($LASTEXITCODE -eq 0) "$old : the notice exits 0"
    Assert-True ($out.Contains("'$old' is now '$new'")) "$old : the notice names the old and the new plugin"
    Assert-True ($out.Contains('migrate-team-family.ps1')) "$old : the notice names the migration command"
    Assert-True ($out.Contains("claude plugin install $new@dkj-marketplace --scope project")) "$old : the notice names the install line, project-scoped"
}

Write-Host "the notice in the install cache's layout -- <name>/<version>/, where no folder is the name" -ForegroundColor Cyan
# Victor's review: the first version read the name from the folder above hooks/, which in the cache is
# the version. Copy one stub into that layout and run it there.
$cache = Join-Path ([System.IO.Path]::GetTempPath()) "team-family-stubs-$PID-$([guid]::NewGuid().ToString('n'))"
try {
    $ver = Join-Path $cache 'dkj-subagents-lifehub\7.10.0'
    New-Item -ItemType Directory -Force -Path $ver | Out-Null
    Copy-Item -Recurse -Path (Join-Path $RepoRoot 'plugins\dkj-subagents\dkj-subagents-lifehub\*') -Destination $ver
    Get-ChildItem -LiteralPath (Join-Path $RepoRoot 'plugins\dkj-subagents\dkj-subagents-lifehub') -Force -Directory -Filter '.claude-plugin' | Copy-Item -Recurse -Destination $ver
    $out = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $ver 'hooks\renamed-notice.ps1') 2>&1 | Out-String)
    Assert-True ($out.Contains("'dkj-subagents-lifehub' is now 'dkj-specialists-lifehub'")) 'from <name>/<version>/ the notice still names the plugin, not the version'
    Assert-True (-not $out.Contains("'7.10.0'")) 'and never the version folder'
} finally {
    if (Test-Path -LiteralPath $cache) { Remove-Item -Recurse -Force -LiteralPath $cache -ErrorAction SilentlyContinue }
}

Write-Host "the core team's stub -- the absolute import every consumer carries" -ForegroundColor Cyan
$persona = Join-Path $RepoRoot 'plugins\dkj-subagents\dkj-subagents-alpha\personas\specialist-01-01-persona.md'
Assert-True (Test-Path -LiteralPath $persona -PathType Leaf) 'the old import path still resolves'
$text = if (Test-Path -LiteralPath $persona) { [System.IO.File]::ReadAllText($persona) } else { '' }
Assert-True ($text.Contains('dkj-specialists-alpha') -and $text.Contains('migrate-team-family.ps1')) 'and what it brings in is the rename notice with the migration command'
Assert-True (Test-Path -LiteralPath (Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-alpha\personas\specialist-01-01-persona.md') -PathType Leaf) 'the real persona sits under the new name'

Write-Host "the migration command the notices name exists" -ForegroundColor Cyan
Assert-True (Test-Path -LiteralPath (Join-Path $RepoRoot 'plugins\dkj-specialists\dkj-specialists-developers\skills\sync-roster\migrate-team-family.ps1') -PathType Leaf) 'sync-roster ships migrate-team-family.ps1'

Write-Host ''
Write-Host "team-family-stubs: $script:pass passed, $script:fail failed"
if ($script:fail -gt 0) { exit 1 }
exit 0
