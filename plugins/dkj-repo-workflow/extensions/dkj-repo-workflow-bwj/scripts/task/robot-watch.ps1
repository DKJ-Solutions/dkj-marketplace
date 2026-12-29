<#
.SYNOPSIS
    The robot machine's watcher (#5481): look at the Asana board every minute and start a paid Claude
    Code round only when there is a card to work.

.DESCRIPTION
    One call is one tick: lock, preconditions, read the board(s), start at most one round, record it,
    log it. The Windows Task Scheduler repeats it every minute (-Install). The rules are in
    scripts/lib/robot-watch-rules.ps1; what a person needs to know is on the robot-watch skill page.

    This script only READS Asana (GET requests), with the token ASANA_ROBOT_PAT, taken from the
    environment or the cloud secrets file. The round it starts never gets that token.

    State and log: %LOCALAPPDATA%\dkj\robot-watch.

    Exit 0: a tick ran, or another one holds the lock. Exit 1: a precondition or the tick failed.

    Pure ASCII (repo convention for .ps1).

.PARAMETER Checkout
    The checkouts the robot works in (a comma list is split). Default: the project paths of
    dkj-repo-workflow-bwj's install records.

.PARAMETER MaxBudgetUsd
    Spend cap per round. 20 is an unmeasured starting value that the pilot sets.

.PARAMETER MaxRoundsPerDay
    Rounds in any 24 hours, over all cards. 24, and the 5 per card, are unmeasured starting values.

.PARAMETER RoundMinutes
    Time cap per round, under the 2 hours after which a claim expires. 110 is an unmeasured starting
    value that the pilot sets.

.PARAMETER DryRun
    Read the board and print what would start. Writes no state, starts nothing. With -Install or
    -Uninstall: only print what would be registered or removed.

.PARAMETER Status
    Print the state and the last log lines.

.PARAMETER StateDir
    The state folder; for the test suite.
#>
[CmdletBinding()]
param(
    [string[]]$Checkout = @(),
    [ValidateRange(0.01, 1000)][double]$MaxBudgetUsd = 20,
    [ValidateRange(1, 115)][int]$RoundMinutes = 110,
    [ValidateRange(1, 1000)][int]$MaxRoundsPerDay = 24,
    [switch]$DryRun,
    [switch]$Status,
    [switch]$Install,
    [switch]$Uninstall,
    [string]$StateDir = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

. (Join-Path $PSScriptRoot '..\lib\robot-watch-rules.ps1')
. (Join-Path $PSScriptRoot '..\lib\repo-root-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\ref-print-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\plugin-payload-lib.ps1')

$TaskName = 'dkj-robot-watch'
if (-not $StateDir) { $StateDir = Join-Path $env:LOCALAPPDATA 'dkj\robot-watch' }
$configRoot = if ($env:CLAUDE_CONFIG_DIR) { $env:CLAUDE_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.claude' }
$named = @(Split-ListArgument $Checkout)

function Get-AccountVariable([string]$Name) {
    $value = [Environment]::GetEnvironmentVariable($Name, 'Process')
    if (-not $value) { $value = [Environment]::GetEnvironmentVariable($Name, 'User') }
    return [string]$value
}

function Read-RobotToken {
    <# Token and Problem. From the environment, else the cloud secrets file, read with the secrets hook's
       own functions (taken from its source, so there is one set of parsing rules and one refusal of a
       file inside a git tree). Only ASANA_ROBOT_PAT is read; there is no fallback to ASANA_PAT. #>
    param([string]$PolicyRoot)
    $token = Get-AccountVariable 'ASANA_ROBOT_PAT'
    if ($token) { return [pscustomobject]@{ Token = $token; Problem = '' } }
    $hook = Join-Path $PolicyRoot 'hooks\secrets-env-sessioncheck.ps1'
    $tokens = $null; $errors = $null
    $ast = [System.Management.Automation.Language.Parser]::ParseFile($hook, [ref]$tokens, [ref]$errors)
    foreach ($name in @('Resolve-SecretsFile', 'Test-InsideGitTree', 'Read-SecretsFile')) {
        $fn = $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }.GetNewClosure(), $true)
        if (-not $fn) { throw "The secrets hook no longer defines $name." }
        . ([scriptblock]::Create($fn.Extent.Text))
    }
    $SecretsFileOverride = ''
    $path = Resolve-SecretsFile
    $problem = ''
    if ($path -and -not (Test-Path -LiteralPath $path -PathType Leaf)) { $problem = "ASANA_ROBOT_PAT is missing: the secrets file $path does not exist." }
    elseif ($path -and (Test-InsideGitTree $path)) { $problem = "ASANA_ROBOT_PAT was not read: $path sits inside a git working tree. Move it out." }
    elseif ($path) {
        $read = Read-SecretsFile -Path $path -Keys @('ASANA_ROBOT_PAT')
        if ($read.Values.ContainsKey('ASANA_ROBOT_PAT')) { return [pscustomobject]@{ Token = [string]$read.Values['ASANA_ROBOT_PAT']; Problem = '' } }
        $problem = "ASANA_ROBOT_PAT is missing from the environment and from $path."
    }
    return [pscustomobject]@{ Token = ''; Problem = $problem }
}

function Get-CheckoutPaths {
    if ($named.Count) { return $named }
    $records = @((Get-PluginRegistryEntries -PluginsHome (Join-Path $configRoot 'plugins') -Plugin 'dkj-repo-workflow-bwj' -Marketplace 'dkj-marketplace').Entries)
    $seen = @{}
    foreach ($r in $records) {
        $path = (Get-PluginEntryProjectPath -Entry $r).TrimEnd('\', '/')
        if ($path -and (Get-PluginEntryValue -Entry $r -Name 'scope') -ne 'user') { $seen[($path -replace '/', '\').ToLowerInvariant()] = $path }
    }
    return @($seen.Values | Sort-Object)
}

function Get-GitLine([string]$Path, [string[]]$GitArgs) {
    $res = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Path, '-c', 'core.fsmonitor=false') + $GitArgs) -Utf8 -DiscardStderr -TimeoutSeconds 30
    if ($res.TimedOut -or -not (Test-NativeExitMeasured -Capture $res) -or $res.ExitCode -ne 0) { return $null }
    return ((@($res.Output) | Where-Object { "$_".Trim() }) -join "`n").Trim()
}

function Get-CheckoutInfo([string]$Path) {
    <# Path, Slug, Board, ReviewCode and Problem of one checkout. scripts\repo-config.ps1 is code, so it
       is loaded only where git alone says it is what origin's default branch holds: on that branch, no
       changes to tracked files, the file tracked, and HEAD contained in origin. Nothing where the
       checkout has no board at all. #>
    $info = [pscustomobject]@{ Path = $Path; Slug = ''; Board = ''; ReviewCode = ''; Problem = '' }
    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { $info.Problem = 'the folder does not exist'; return $info }
    $info.Slug = Get-RobotRepoSlug -Url ([string](Get-GitLine $Path @('remote', 'get-url', 'origin')))
    $head = [string](Get-GitLine $Path @('symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD'))
    $default = if ($head) { $head -replace '^origin/', '' } else { 'main' }
    $branch = Get-GitLine $Path @('branch', '--show-current')
    $status = if ($null -ne $branch) { Get-GitLine $Path @('status', '--porcelain', '--untracked-files=no') }
    $info.Problem = if (-not $info.Slug) { 'it has no GitHub origin' }
    elseif ($null -eq $branch -or $null -eq $status) { 'git could not read the checkout' }
    elseif ($branch -cne $default) { "it is not on $default" }
    elseif ($status) { 'it has changes to tracked files' }
    elseif ($null -eq (Get-GitLine $Path @('ls-files', '--error-unmatch', '--', 'scripts/repo-config.ps1'))) { 'scripts/repo-config.ps1 is not tracked' }
    elseif ($null -eq (Get-GitLine $Path @('merge-base', '--is-ancestor', 'HEAD', "refs/remotes/origin/$default"))) { "HEAD is not contained in origin/$default" }
    else { '' }
    if ($info.Problem) { return $info }

    # The config runs without the two secrets in the environment; they are read into this script later.
    $hidden = @{}
    foreach ($name in @('ASANA_ROBOT_PAT', 'ASANA_PAT', 'ANTHROPIC_API_KEY')) {
        $hidden[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
        [Environment]::SetEnvironmentVariable($name, [NullString]::Value, 'Process')
    }
    try {
        $seam = & {
            Set-StrictMode -Off
            . $args[0]
            $has = { param($n) @($ExecutionContext.InvokeCommand.GetCommands($n, 'Function', $false)).Count -gt 0 }
            @{
                Board  = if (& $has 'Get-AsanaProjectGid') { [string](Get-AsanaProjectGid) } else { '' }
                Review = if (& $has 'Get-AsanaStageMap') { [string](Get-AsanaStageMap)['InReview'] } else { '' }
                Trunk  = if (& $has 'Get-TrunkBranchName') { [string](Get-TrunkBranchName) } else { '' }
            }
        } (Join-Path $Path 'scripts\repo-config.ps1')
    } catch {
        $info.Problem = 'scripts/repo-config.ps1 could not be loaded'
        return $info
    } finally {
        foreach ($name in @($hidden.Keys)) { if ($hidden[$name]) { [Environment]::SetEnvironmentVariable($name, $hidden[$name], 'Process') } }
    }
    if ($seam.Board -notmatch '\A[0-9]+\z') { return }
    $info.Board = $seam.Board
    $info.ReviewCode = if ($seam.Review) { $seam.Review } else { '3' }
    # The round itself stops off the repo's own trunk.
    if ($seam.Trunk -and $branch -cne $seam.Trunk) { $info.Problem = "it is not on $($seam.Trunk)" }
    return $info
}

# --- -Status -----------------------------------------------------------------------------------------
if ($Status) {
    Write-Output "state folder: $StateDir"
    try {
        $state = Read-RobotState -StateDir $StateDir
        foreach ($gid in @($state.cards.Keys | Sort-Object)) {
            $c = $state.cards[$gid]
            Write-Output "card $gid pending=$($c.pending) attempts=$($c.attempts) lastExit=$($c.lastExit) lastRound=$($c.mark) retryAfter=$($c.retryAfter)"
        }
        foreach ($path in @($state.checkouts.Keys)) { Write-Output "checkout $path not ready: $($state.checkouts[$path])" }
        Write-Output "rounds in the last 24 hours: $(Get-RobotRoundCount -State $state -Now ([DateTime]::UtcNow))"
    } catch { Write-Output (ConvertTo-ConsoleStrippedText ([string]$_.Exception.Message)) }
    $log = Join-Path $StateDir 'robot-watch.log'
    if (Test-Path -LiteralPath $log -PathType Leaf) { Get-Content -LiteralPath $log -Encoding UTF8 -Tail 15 }
    exit 0
}

# --- -Install / -Uninstall ---------------------------------------------------------------------------
if ($Uninstall) {
    if ($DryRun) { Write-Output "would remove the scheduled task $TaskName."; exit 0 }
    Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
    Write-Output "removed the scheduled task $TaskName."
    exit 0
}
if ($Install) {
    # The plugin cache has a versioned path that an update removes; the marketplace clone's path stays.
    $clone = Join-Path $configRoot 'plugins\marketplaces\dkj-marketplace'
    $installed = Join-Path $clone 'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\scripts\task\robot-watch.ps1'
    if (-not (Test-Path -LiteralPath $installed -PathType Leaf)) {
        Write-Output "REFUSED: $installed does not exist. Update the marketplace clone to a release that has robot-watch, then install again."
        exit 1
    }
    $resolved = @()
    foreach ($path in $named) {
        if (-not (Test-Path -LiteralPath $path -PathType Container)) {
            Write-Output "REFUSED: the checkout $path does not exist."
            exit 1
        }
        # A trailing backslash would escape the closing quote of the task's argument.
        $resolved += (Resolve-Path -LiteralPath $path).ProviderPath.TrimEnd('\')
    }
    $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    $argument = "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$installed`" -MaxBudgetUsd $($MaxBudgetUsd.ToString([System.Globalization.CultureInfo]::InvariantCulture)) -RoundMinutes $RoundMinutes -MaxRoundsPerDay $MaxRoundsPerDay"
    if ($resolved.Count) { $argument += " -Checkout `"$($resolved -join ',')`"" }
    Write-Output 'BEFORE SWITCHING THIS ON:'
    Write-Output '  - disable the desktop app''s robot tasks for the same checkouts; never run both.'
    Write-Output '  - the owner''s manual start disappears: a card assigned to the robot''s account starts a paid round by'
    Write-Output '    itself. Review the sender list (robot-senders.txt) and the board''s membership first.'
    Write-Output "task: $TaskName, every minute, as the current user while signed in, one instance at a time"
    Write-Output "runs: $powershell $argument"
    Write-Output "in:   $clone"
    if ($DryRun) { Write-Output 'dry run: nothing registered.'; exit 0 }
    $action = New-ScheduledTaskAction -Execute $powershell -Argument $argument -WorkingDirectory $clone
    $trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 1)
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive
    # No execution limit: -RoundMinutes bounds the round, and the scheduler must not cut it off.
    $settings = New-ScheduledTaskSettingsSet -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
    [void](Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Settings $settings -Force)
    Write-Output "registered $TaskName."
    exit 0
}

# --- one tick ----------------------------------------------------------------------------------------
$lock = $null
if (-not $DryRun) {
    $lock = Enter-RobotLock -StateDir $StateDir
    if ($null -eq $lock) { exit 0 }
}
function Stop-RobotTick([string[]]$Lines) {
    foreach ($line in $Lines) {
        $line = ConvertTo-ConsoleStrippedText ([string]$line)
        Write-Output "REFUSED: $line"
        if (-not $DryRun) { Add-RobotLogLine -StateDir $StateDir -Message "REFUSED: $line" -Once }
    }
    exit 1
}
try {
    $policyRoot = Resolve-DkjPolicyRoot -From $PSScriptRoot -Marker 'skills\scheduled-tasks\tasks\bwj-asana-sweep.md'
    . (Join-Path $policyRoot 'scripts\lib\native-capture-lib.ps1')

    # Before the secrets are read, so no checkout's config can see them.
    $checkouts = @(foreach ($path in @(Get-CheckoutPaths)) { Get-CheckoutInfo $path })
    $secret = Read-RobotToken -PolicyRoot $policyRoot
    $marker = Get-AccountVariable 'DKJ_ROBOT_MACHINE'
    $apiKey = Get-AccountVariable 'ANTHROPIC_API_KEY'
    $problems = @(Get-RobotPreconditionProblem -Marker $marker -HasApiKey ([bool]$apiKey) -HasToken ([bool]$secret.Token) -TokenProblem $secret.Problem)
    if ($problems.Count) { Stop-RobotTick $problems }
    if (-not $checkouts.Count) { Stop-RobotTick 'no usable checkout: name them with -Checkout, or install dkj-repo-workflow-bwj in each.' }

    $token = $secret.Token
    $get = { param($Uri) Invoke-RestMethod -Method GET -Uri $Uri -Headers @{ Authorization = "Bearer $token" } -TimeoutSec 60 }
    $setEnv = @{ DKJ_ROBOT_MACHINE = '1'; ANTHROPIC_API_KEY = $apiKey }
    $run = {
        param($Info, $Kind, $Gid)
        $file = Join-Path $policyRoot "skills\scheduled-tasks\tasks\$(Get-RobotPromptName -Slug $Info.Slug)"
        $prompt = New-RobotPrompt -Body (Get-RobotPromptBody -Text ([System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8))) -Kind $Kind -Gid $Gid
        $claude = Get-Command -Name claude -All -CommandType Application -ErrorAction SilentlyContinue |
            Where-Object { $_.Extension -in @('.exe', '.cmd', '.bat') } | Select-Object -First 1
        if (-not $claude) { throw 'claude is not on PATH.' }
        $psi = New-RobotStartInfo -ClaudePath $claude.Source -Arguments (Get-RobotClaudeArguments -MaxBudgetUsd $MaxBudgetUsd) -WorkingDirectory $Info.Path -SetEnv $setEnv
        Invoke-RobotProcess -StartInfo $psi -Prompt $prompt -TimeoutSeconds ($RoundMinutes * 60)
    }
    Invoke-RobotTick -StateDir $StateDir -Checkouts $checkouts -Get $get -GetReadiness { param($Info) $Info.Problem } -Run $run -MaxRoundsPerDay $MaxRoundsPerDay -DryRun:$DryRun
} catch {
    Stop-RobotTick ([string]$_.Exception.Message)
} finally {
    if ($lock) { $lock.Dispose() }
}
exit 0
