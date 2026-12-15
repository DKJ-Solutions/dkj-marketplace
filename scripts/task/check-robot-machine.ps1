<#
.SYNOPSIS
    Check whether THIS machine meets the requirements for acting as "the robot": one central PC that
    runs Claude Code and works a queue of GitHub issues colleagues file (issue #5162).

.DESCRIPTION
    WHY A CHECK AND NOT A SETUP NOTE. Which PC becomes the robot is not decided, and swapping robots
    must stay easy. A page of setup notes describes one machine; a check tells ANY machine, in one run,
    which requirement it misses. The requirements themselves, and why each one is there, are on the
    robot-machine skill page; this script holds the same list, one check per requirement.

    THE ONE REQUIREMENT THAT IS ABOUT THE TERMS, NOT THE TOOLING. The robot authenticates with a Console
    API key (ANTHROPIC_API_KEY), never with one person's claude.ai subscription: Anthropic's Claude Code
    legal page says Pro/Max limits assume ordinary, individual usage and that plan credentials may not
    route requests on behalf of others, while an API key configured on a machine for the customer's own
    authorized users is allowed. Claude Code prefers ANTHROPIC_API_KEY over a subscription login when
    both are present, so a set key is what decides the billing. The key's VALUE is never printed, only
    where it was found.

    READ-ONLY. It reads ANTHROPIC_API_KEY (this run's and the account's) and CLAUDE_CONFIG_DIR, asks
    claude, gh, git (the global name and email) and, on Windows, powercfg, and looks for one folder. It writes nothing, and makes no network call: gh is read
    through 'gh auth status', which reads the keyring.

    Verdicts: [ERROR] a requirement this machine misses (exit 1), [INFO] one worth knowing that does not
    stop the robot, [OK] met, [SKIP] not applicable here (the sleep check off Windows).

    Machine-level: it resolves no repo root, so it runs the same from any folder. Pure ASCII, per this
    repo's script-layer convention.

.PARAMETER FactsFile
    A JSON file holding the facts the checks judge, instead of reading them from this machine. For the
    test suite; a person never types this. Keys: ApiKeyScope ('process', 'user' or ''), ClaudeVersion,
    GhLogin, GitName, GitEmail, MarketplaceDir (bool), IsWindows (bool), StandbyAcSeconds (int; -1 when
    it could not be read).

.EXAMPLE
    ./scripts/task/check-robot-machine.ps1
#>
[CmdletBinding()]
param(
    [string]$FactsFile = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# The source-repo guard, wired the way every shared entry point wires it.
$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\git-identity-lib.ps1')

$script:errors = 0
$script:infos = 0

# The marketplace this workflow's plugins come from; the robot needs its clone to load them.
$MarketplaceName = 'dkj-marketplace'

function Get-ApiKeyScope {
    <# Where ANTHROPIC_API_KEY is set: 'process' (this run sees it), 'user' (set for the account, so a
       newly started Claude Code or Desktop app sees it), or ''. Never returns the value. #>
    if ([Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY', 'Process')) { return 'process' }
    if ([Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY', 'User')) { return 'user' }
    return ''
}

function Get-NativeFirstLine {
    <# The first non-blank stdout line of a native command, or '' when it is absent or fails. #>
    param([string]$FilePath, [string[]]$Arguments)
    $res = $null
    try {
        $res = Invoke-NativeCapture -FilePath $FilePath -Arguments $Arguments -Utf8 -DiscardStderr
    } catch {
        return ''
    }
    if (-not $res) { return '' }
    if ($res.ExitCode -ne 0 -and (Test-NativeExitMeasured -Capture $res)) { return '' }
    $line = @($res.Output) | Where-Object { $_ -and ([string]$_).Trim() } | Select-Object -First 1
    if (-not $line) { return '' }
    return ([string]$line).Trim()
}

function Get-StandbyAcSeconds {
    <# The AC sleep timeout in seconds, 0 for never, -1 when powercfg could not be read.

       The read keys on the values, not the labels, because parts of powercfg's output are localized
       (measured on a Dutch Windows: the unit line and the subgroup names). The query for one setting
       ends with two hex index lines, AC first and DC second. #>
    $res = $null
    try {
        $res = Invoke-NativeCapture -FilePath 'powercfg' -Arguments @('/query', 'SCHEME_CURRENT', 'SUB_SLEEP', 'STANDBYIDLE') -Utf8 -DiscardStderr
    } catch {
        return -1
    }
    if (-not $res) { return -1 }
    $hex = @(@($res.Output) | ForEach-Object {
            $m = [regex]::Match([string]$_, ':\s*0x([0-9a-fA-F]{8})\s*$')
            if ($m.Success) { $m.Groups[1].Value }
        })
    if ($hex.Count -lt 2) { return -1 }
    return [int][Convert]::ToInt64($hex[$hex.Count - 2], 16)
}

function Get-ClaudeConfigRoot {
    if ($env:CLAUDE_CONFIG_DIR) { return $env:CLAUDE_CONFIG_DIR }
    return (Join-Path (Get-UserClaudeHome) '.claude')
}

function Get-MachineFacts {
    $onWindows = ($env:OS -eq 'Windows_NT')
    $marketDir = Join-Path (Get-ClaudeConfigRoot) (Join-Path 'plugins\marketplaces' $MarketplaceName)
    return [pscustomobject]@{
        ApiKeyScope      = Get-ApiKeyScope
        ClaudeVersion    = Get-NativeFirstLine -FilePath 'claude' -Arguments @('--version')
        GhLogin          = Get-ActiveGhAccount
        # --global, not the effective config of whatever folder this runs in: a repo's local identity
        # would pass here and be absent in every other folder the robot works in.
        GitName          = Get-NativeFirstLine -FilePath 'git' -Arguments @('config', '--global', 'user.name')
        GitEmail         = Get-NativeFirstLine -FilePath 'git' -Arguments @('config', '--global', 'user.email')
        MarketplaceDir   = [bool](Test-Path -LiteralPath $marketDir -PathType Container)
        IsWindows        = $onWindows
        StandbyAcSeconds = if ($onWindows) { Get-StandbyAcSeconds } else { -1 }
    }
}

$facts = if ($FactsFile) { Get-Content -LiteralPath $FactsFile -Raw | ConvertFrom-Json } else { Get-MachineFacts }

Write-Host 'check-robot-machine: does this machine meet the robot requirements?'

# 1. The API key -- the requirement the terms set.
switch ([string]$facts.ApiKeyScope) {
    'process' { Write-Ok 'api-key: ANTHROPIC_API_KEY is set for this run (Claude Code prefers it over a subscription login).' }
    'user'    { Write-Ok 'api-key: ANTHROPIC_API_KEY is set for this account; a Claude Code or Desktop app started after it was set sees it.' }
    default   { Write-Failure 'api-key: ANTHROPIC_API_KEY is not set. The robot runs on a Console API key, never on one person''s claude.ai subscription -- set it as a user environment variable (System Properties > Environment Variables, so the key stays out of shell history) and restart Claude.' }
}

# 2. Claude Code itself.
if ([string]$facts.ClaudeVersion) { Write-Ok "claude: $([string]$facts.ClaudeVersion)" }
else { Write-Failure 'claude: the claude command does not answer here. Install Claude Code and make sure claude is on PATH.' }

# 3. GitHub -- the queue lives there.
if ([string]$facts.GhLogin) { Write-Ok "gh: signed in as '$([string]$facts.GhLogin)'. Every claim, branch and comment the robot makes carries this account." }
else { Write-Failure 'gh: no signed-in GitHub account. Run gh auth login with the account the robot works under.' }

# 4. Git identity -- the robot commits.
if ([string]$facts.GitName -and [string]$facts.GitEmail) { Write-Ok "git: commits as '$([string]$facts.GitName)'." }
else { Write-Failure 'git: the global user.name or user.email is not set. Set both with git config --global, matching the gh account.' }

# 5. The plugins -- the sweep and its scripts come from the marketplace.
if ([bool]$facts.MarketplaceDir) { Write-Ok "plugins: the $MarketplaceName marketplace is cloned on this machine." }
else { Write-Failure "plugins: no $MarketplaceName marketplace clone. Run claude plugin marketplace add DKJ-Solutions/$MarketplaceName, then install the plugins." }

# 6. Staying awake -- a scheduled task does not run on a sleeping machine.
if (-not [bool]$facts.IsWindows) {
    Write-Skip 'sleep: not read off Windows -- make sure this machine does not sleep while it is the robot.'
} else {
    $standby = [int]$facts.StandbyAcSeconds
    if ($standby -eq 0) { Write-Ok 'sleep: never sleeps on AC power.' }
    elseif ($standby -lt 0) { Write-Info 'sleep: the AC sleep timeout could not be read. A scheduled task does not run while the machine sleeps.' }
    else { Write-Info "sleep: sleeps after $([int]($standby / 60)) minute(s) on AC power, and a scheduled task does not run while it sleeps. powercfg /change standby-timeout-ac 0 keeps it awake." }
}

Write-CheckSummary
