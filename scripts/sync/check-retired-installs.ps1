<#
.SYNOPSIS
    Before a compatibility layer is removed: list every project on THIS machine that still installs or
    enables a plugin id this marketplace no longer declares, and every project that installs one of its
    plugins without a record in consumers/ (#4676).

.DESCRIPTION
    A step that removes a compatibility layer -- the legacy-prefix fallback #4618 step 5 dropped -- has to
    decide that nobody still uses the old names. Until now that was the register alone (consumers/*.json),
    and the register only knows the consumers somebody registered: an unregistered consumer reads as
    migrated. That is how phone-factory broke on v8.1.0 (#4675).

    A second source exists on every machine: ~/.claude/plugins/installed_plugins.json lists, per plugin
    id, the projectPath of every project-scope install. It is per machine, so it COMPLEMENTS the register
    and never replaces it. It is read through the shared reader (Get-InstallRecord), and "retired" is
    decided by the same function tidy-machine uses (Get-RetiredNameInstallRecords): a record whose plugin
    name this marketplace's marketplace.json no longer lists, for a checkout still on this machine. Two
    questions:

      1. RETIRED IDS, and whether they are still in USE. The projects read are every registered checkout
         that resolves here plus every project a record names, and each one's settings chain is read
         (Get-EnabledPlugins, user layer included). An ENABLE is what breaks a consumer, and it needs no
         install record to do that, so an enable is checked whether or not a record exists:
           [BLOCKS]  the project still ENABLES the retired id -- a session there asks for a plugin the
                     marketplace no longer ships. The layer for that name must not be removed yet.
           [STALE]   installed, enabled nowhere. Harmless to the removal; tidy-machine reports the record
                     with the uninstall that clears it.
         A record whose checkout is gone is tidy-machine's orphan lane, not this check's: a folder that is
         not there cannot use anything. Paths are compared case- and separator-insensitively, so two
         spellings of one folder are one project.
      2. UNREGISTERED PROJECTS. A project on this machine holding a record of this marketplace, current or
         retired, that no consumers/*.json localCheckout resolves to here -> [UNREGISTERED]. Not a blocker
         by itself (question 1 already reads that project's enables); it says the register cannot vouch
         for that project, which is the blind spot #4675 measured.

    -Prefix narrows question 1 to retired names starting with it (e.g. 'dkj-subagents-'), for the one layer
    about to be removed.

    ADVISORY WHERE IT CANNOT READ. A missing or unparsable administration file is a [SKIP] naming the path:
    no record was read, which is not evidence that nobody uses a retired name. The registered projects'
    enables are still read.

    Read-only. Pure ASCII (repo convention for .ps1).

    Exit code: 0 = nothing read here blocks a removal; 1 = at least one [BLOCKS], or the marketplace
    manifest could not be read or lists no plugins.

.PARAMETER Prefix
    Only retired names starting with this prefix count in question 1.

.PARAMETER RepoRootOverride
    (For tests) The marketplace repo root instead of the one this script sits in.

.PARAMETER UserHomeOverride
    (For tests) The home folder whose .claude/plugins/installed_plugins.json is read.
#>
[CmdletBinding()]
param(
    [string]$Prefix = '',
    [string]$RepoRootOverride = '',
    [string]$UserHomeOverride = ''
)

$ErrorActionPreference = 'Stop'

$root = if ($RepoRootOverride) { [System.IO.Path]::GetFullPath($RepoRootOverride).TrimEnd('\', '/') }
        else { (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path }
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\consumer-dashboard-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\tidy-lib.ps1')
$scopeRoot = [System.IO.Path]::GetFullPath((Join-Path $root '..\..'))

function Get-PathKey([string]$Path) {
    return ([System.IO.Path]::GetFullPath($Path)).TrimEnd('\', '/').ToLowerInvariant()
}

Write-Host '== check-retired-installs: who on this machine still uses a name the marketplace no longer declares ==' -ForegroundColor Cyan

# --- What the marketplace declares today -----------------------------------------------------------------
$manifestPath = Join-Path $root '.claude-plugin\marketplace.json'
try { $market = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json }
catch { Write-Host "[ERROR] could not read $manifestPath -- $(Format-SafeProseToken -Value $_.Exception.Message)" -ForegroundColor Red; exit 1 }
$marketName = [string]$market.name
$live = @(@($market.plugins) | ForEach-Object { [string]$_.name } | Where-Object { $_ })
# An empty list would make every name "unknown" to Get-RetiredNameInstallRecords, so a broken manifest
# would read as a clean machine. It is an error, like an unreadable one.
if (-not $marketName -or $live.Count -eq 0) {
    Write-Host "[ERROR] $manifestPath names no marketplace or no plugins -- nothing to compare against." -ForegroundColor Red
    exit 1
}
$liveNames = @{ $marketName = $live }
$suffix = "@$marketName"
$prefixOk = { param($r) (-not $Prefix) -or $r.Plugin.StartsWith($Prefix, [StringComparison]::OrdinalIgnoreCase) }

# --- This machine's install administration ---------------------------------------------------------------
# Unreadable is a [SKIP] for the record half only: the enables below are still read, because an enable
# is what breaks a consumer, and it needs no install record to do so.
$admin = Get-InstallRecord -RepoRoot $root -UserHomeOverride $UserHomeOverride
$ours = @()
if ($admin.Exists -and $admin.Readable) {
    $ours = @($admin.AllRecords | Where-Object { $_.Id -and $_.ProjectPath -and ([string]$_.Id).EndsWith($suffix, [StringComparison]::Ordinal) })
} else {
    $why = if (-not $admin.Exists) { 'does not exist' } else { "did not parse ($(Format-SafeProseToken -Value $admin.Error))" }
    Write-Host "[SKIP] install administration '$($admin.Path)' $why -- no install record read, which is not evidence that nobody uses a retired name. The registered projects' enables are still read." -ForegroundColor Yellow
}

# --- The projects to read: every registered checkout here, and every project a record names --------------
# Keyed by Get-PathKey, so two spellings of one folder are one project.
$projects = @{}
$registered = @{}
foreach ($f in @(Get-ChildItem -LiteralPath (Join-Path $root 'consumers') -Filter '*.json' -File -ErrorAction SilentlyContinue)) {
    try { $m = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { continue }
    $full = Resolve-RegisteredCheckout -Root $root -LocalCheckout $m.localCheckout -ScopeRoot $scopeRoot
    if ($full) { $k = Get-PathKey $full; $registered[$k] = $f.Name; $projects[$k] = $full }
}
$recordsByKey = @{}
foreach ($r in $ours) {
    $p = [string]$r.ProjectPath
    if (-not (Test-Path -LiteralPath $p -PathType Container)) { continue }   # tidy-machine's orphan lane
    $k = Get-PathKey $p
    if (-not $projects.ContainsKey($k)) { $projects[$k] = $p }
    if (-not $recordsByKey.ContainsKey($k)) { $recordsByKey[$k] = @() }
    $recordsByKey[$k] += $r
}

# --- 1. Retired ids: enabled (blocks) or only installed (stale) ------------------------------------------
$blocks = 0; $stale = 0
foreach ($k in @($projects.Keys | Sort-Object)) {
    $path = $projects[$k]
    $exists = @{ $path = $true }
    $en = Get-EnabledPlugins -RepoRoot $path -UserHomeOverride $UserHomeOverride
    $enabledOurs = @(@($en.Ids) | Where-Object { ([string]$_).EndsWith($suffix, [StringComparison]::Ordinal) } |
        ForEach-Object { [pscustomobject]@{ Id = [string]$_; ProjectPath = $path; Scope = '' } })
    $retiredEnabled = @(Get-RetiredNameInstallRecords -Records $enabledOurs -LivePluginNames $liveNames -PathExists $exists | Where-Object { & $prefixOk $_ })
    $recs = @(@($recordsByKey[$k]) | Where-Object { $_ } | ForEach-Object { [pscustomobject]@{ Id = $_.Id; ProjectPath = $path; Scope = $_.Scope } })
    $retiredInstalled = @(Get-RetiredNameInstallRecords -Records $recs -LivePluginNames $liveNames -PathExists $exists | Where-Object { & $prefixOk $_ })
    $installedIds = @($retiredInstalled | ForEach-Object { $_.Id })
    $enabledIds = @($retiredEnabled | ForEach-Object { $_.Id })

    foreach ($id in @($enabledIds | Sort-Object -Unique)) {
        $blocks++
        $rec = if ($installedIds -contains $id) { '' } else { ', with no install record here' }
        Write-Host "[BLOCKS] $path -- still ENABLES $id (in $($en.LayerById[$id])$rec). Migrate that repo before the layer goes." -ForegroundColor Red
    }
    foreach ($id in @($installedIds | Where-Object { $enabledIds -notcontains $_ } | Sort-Object -Unique)) {
        $stale++
        Write-Host "[STALE]  $path -- $id is installed but enabled nowhere; tidy-machine reports the record and its uninstall."
    }
}
if ($blocks -eq 0 -and $stale -eq 0) {
    $scopeText = if ($Prefix) { " under '$Prefix'" } else { '' }
    Write-Host "[OK] no project read here enables or installs a retired $marketName plugin$scopeText." -ForegroundColor Green
}

# --- 2. Unregistered projects ----------------------------------------------------------------------------
$unregistered = @($recordsByKey.Keys | Where-Object { -not $registered.ContainsKey($_) } | ForEach-Object { $projects[$_] } | Sort-Object)
if ($unregistered.Count -eq 0) {
    Write-Host "[OK] every project on this machine that installs a $marketName plugin resolves to a record under consumers/." -ForegroundColor Green
} else {
    foreach ($u in $unregistered) {
        Write-Host "[UNREGISTERED] $u -- installs a $marketName plugin, and no consumers/*.json localCheckout resolves to it here. The register cannot vouch for it: add a record, or add this path as a localCheckout candidate." -ForegroundColor Yellow
    }
}

Write-Host ''
Write-Host ("Summary: {0} blocking, {1} stale, {2} unregistered project(s), over {3} project(s) read. This machine only; the register covers the rest." -f $blocks, $stale, $unregistered.Count, $projects.Count)
if ($blocks -gt 0) { exit 1 }
exit 0
