<#
.SYNOPSIS
    Regression tests for scripts/sync/check-retired-installs.ps1 (issue #4676).

.DESCRIPTION
    Dependency-free: only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/check-retired-installs.tests.ps1

    One fixture workspace carries a marketplace tree, a user home with its own installed_plugins.json, and
    three projects: a registered one still ENABLING a retired id (blocks), a registered one only holding a
    retired record (stale), and an unregistered one installing a current plugin. The check runs in a child
    interpreter, so its exit code is the real one. Fixture trees carry $PID (repo convention). Pure ASCII.
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../..')).Path
$Script   = Join-Path $RepoRoot 'scripts/sync/check-retired-installs.ps1'

$script:pass = 0
$script:fail = 0

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}

function Set-Json([string]$Path, $Object) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force | Out-Null
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, ($Object | ConvertTo-Json -Depth 8), $enc)
}

function Invoke-Check([string[]]$Extra = @()) {
    $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-RepoRootOverride', $market, '-UserHomeOverride', $home_) + $Extra
    $out = & powershell.exe @a 2>&1
    return [pscustomobject]@{ Code = $LASTEXITCODE; Out = ($out -join "`n") }
}

$ws = Join-Path ([System.IO.Path]::GetTempPath()) ("retired-installs-$PID-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
try {
    # Layout: <ws>\hub\market is the marketplace repo, so its scope root (two levels up) is <ws> and the
    # projects sit beside it under <ws>\hub, as consumers sit beside this repo.
    $market  = Join-Path $ws 'hub\market'
    $home_   = Join-Path $ws 'home'
    $blocked = Join-Path $ws 'hub\blocked'
    $stale   = Join-Path $ws 'hub\stale'
    $unreg   = Join-Path $ws 'hub\unreg'
    $norec   = Join-Path $ws 'hub\norec'
    foreach ($d in @($market, $blocked, $stale, $unreg, $norec)) { New-Item -ItemType Directory -Path $d -Force | Out-Null }

    Set-Json (Join-Path $market '.claude-plugin\marketplace.json') @{ name = 'mkt'; plugins = @(@{ name = 'new-alpha'; source = './x' }) }
    Set-Json (Join-Path $market 'consumers\blocked.json') @{ repo = 'o/blocked'; localCheckout = '../blocked'; plugins = @() }
    Set-Json (Join-Path $market 'consumers\stale.json')   @{ repo = 'o/stale';   localCheckout = '../stale';   plugins = @() }
    # Registered, enables a retired id, and holds NO install record for it: the #4675 shape.
    Set-Json (Join-Path $market 'consumers\norec.json')   @{ repo = 'o/norec';   localCheckout = '../norec';   plugins = @() }
    Set-Json (Join-Path $norec '.claude\settings.json')   @{ enabledPlugins = @{ 'old-gamma@mkt' = $true } }

    Set-Json (Join-Path $blocked '.claude\settings.json') @{ enabledPlugins = @{ 'old-alpha@mkt' = $true; 'new-alpha@mkt' = $true } }
    Set-Json (Join-Path $stale '.claude\settings.json')   @{ enabledPlugins = @{ 'new-alpha@mkt' = $true } }
    Set-Json (Join-Path $unreg '.claude\settings.json')   @{ enabledPlugins = @{ 'new-alpha@mkt' = $true } }

    $rec = { param($p) @{ scope = 'project'; projectPath = $p; version = '1.0.0'; installPath = 'x' } }
    $adminPath = Join-Path $home_ '.claude\plugins\installed_plugins.json'
    Set-Json $adminPath @{ version = 2; plugins = [ordered]@{
        # The record under hub\nope names a checkout that is gone: tidy-machine's orphan lane, never this check's.
        'old-alpha@mkt'         = @((& $rec $blocked), (& $rec $stale), (& $rec (Join-Path $ws 'hub\nope')))
        'old-beta@mkt'          = @((& $rec $stale))
        # The unregistered project twice, under two spellings of one folder: one project, one finding.
        'new-alpha@mkt'         = @((& $rec $blocked), (& $rec $stale), (& $rec $unreg), (& $rec ($unreg.ToUpperInvariant() + '\')))
        'gone-plugin@elsewhere' = @((& $rec $unreg))
    } }

    $r = Invoke-Check
    Assert-True ($r.Code -eq 1) 'a project still enabling a retired id -- exit 1'
    Assert-True ($r.Out -match '\[BLOCKS\][^\n]*hub\\blocked[^\n]*old-alpha@mkt') '[BLOCKS] names the project and the retired id it enables'
    Assert-True ($r.Out -match '\[STALE\][^\n]*hub\\stale[^\n]*old-alpha@mkt' -and $r.Out -match '\[STALE\][^\n]*hub\\stale[^\n]*old-beta@mkt') '[STALE] for retired records nothing enables'
    Assert-True ($r.Out -notmatch '(BLOCKS|STALE)[^\n]*new-alpha') 'a declared plugin is never reported as retired'
    Assert-True ($r.Out -notmatch 'gone-plugin@elsewhere') 'another marketplace''s record is out of scope'
    Assert-True ($r.Out -notmatch 'hub\\nope') 'a record whose checkout is gone is not reported here'
    Assert-True ($r.Out -match '\[BLOCKS\][^\n]*hub\\norec[^\n]*old-gamma@mkt[^\n]*no install record') '[BLOCKS] for a retired id ENABLED with no install record at all'
    Assert-True (@([regex]::Matches($r.Out, '\[UNREGISTERED\]')).Count -eq 1 -and $r.Out -match '(?i)\[UNREGISTERED\][^\n]*hub\\unreg') 'two spellings of one folder -- one [UNREGISTERED] line'
    Assert-True ($r.Out -notmatch '\[UNREGISTERED\][^\n]*hub\\(blocked|stale|norec)') '[UNREGISTERED] never for a registered project'
    Assert-True ($r.Out -match 'Summary: 2 blocking, 2 stale, 1 unregistered') 'summary counts'

    $r = Invoke-Check @('-Prefix', 'old-beta')
    Assert-True ($r.Code -eq 0 -and $r.Out -notmatch '\[BLOCKS\]' -and $r.Out -match '\[STALE\][^\n]*old-beta@mkt' -and $r.Out -notmatch 'old-(alpha|gamma)@mkt') '-Prefix narrows the retired names to the one layer'

    # The no-record blocker is still read when the administration is missing.
    $saved = Get-Content -LiteralPath $adminPath -Raw
    Remove-Item -LiteralPath $adminPath -Force
    $r = Invoke-Check
    Assert-True ($r.Code -eq 1 -and $r.Out -match '\[SKIP\][^\n]*not evidence' -and $r.Out -match '\[BLOCKS\][^\n]*old-gamma@mkt') 'no administration -- [SKIP] for records, enables still read and still block'
    [System.IO.File]::WriteAllText($adminPath, $saved)

    # Both blockers migrate: nothing blocks any more.
    Set-Json (Join-Path $blocked '.claude\settings.json') @{ enabledPlugins = @{ 'new-alpha@mkt' = $true } }
    Set-Json (Join-Path $norec '.claude\settings.json')   @{ enabledPlugins = @{ 'new-alpha@mkt' = $true } }
    $r = Invoke-Check
    Assert-True ($r.Code -eq 0 -and $r.Out -match 'Summary: 0 blocking, 3 stale') 'after migration -- exit 0, the record reads stale'

    Remove-Item -LiteralPath $adminPath -Force
    $r = Invoke-Check
    Assert-True ($r.Code -eq 0 -and $r.Out -match '\[SKIP\]' -and $r.Out -match 'not evidence') 'no administration, nothing enabled -- advisory [SKIP], exit 0'

    [System.IO.File]::WriteAllText($adminPath, '{ not json')
    $r = Invoke-Check
    Assert-True ($r.Code -eq 0 -and $r.Out -match '\[SKIP\][^\n]*did not parse') 'unparsable administration -- advisory [SKIP], exit 0'

    Set-Json (Join-Path $market '.claude-plugin\marketplace.json') @{ name = 'mkt'; plugins = @() }
    $r = Invoke-Check
    Assert-True ($r.Code -eq 1 -and $r.Out -match '\[ERROR\][^\n]*no plugins') 'a manifest listing no plugins -- [ERROR], exit 1, never a clean machine'
}
finally {
    if (Test-Path -LiteralPath $ws) { Remove-Item -LiteralPath $ws -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
if ($script:fail -gt 0) {
    Write-Host "FAIL: $($script:fail) failed, $($script:pass) passed." -ForegroundColor Red
    exit 1
}
Write-Host "OK: all $($script:pass) asserts passed." -ForegroundColor Green
exit 0
