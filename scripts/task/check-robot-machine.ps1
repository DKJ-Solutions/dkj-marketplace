<#
.SYNOPSIS
    Check whether THIS machine meets the requirements for acting as "the robot": one central PC that
    runs Claude Code and works the Asana cards colleagues hand it (issues #5162, #5302).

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

    THE STORE REPO CHECKOUTS (#5171). The robot runs bwj-asana-sweep once per store repo, in that repo's
    checkout (#5302), and that task stops at once on a checkout that is off its trunk or has changes. So
    each checkout is a requirement too: it is a git checkout, on its trunk (origin/HEAD, else 'main'),
    with nothing uncommitted or untracked, and dkj-repo-workflow and dkj-repo-workflow-bwj are installed
    for its path (a user-scope record counts for every path). Which checkouts: the project paths of
    dkj-repo-workflow-bwj's install records, because the task needs that plugin in its repo and that
    plugin is installed per store repo; -Checkout names them instead, for a checkout with no record yet.
    The repos' own git hooks and fsmonitor are switched off for these reads, as sync-trunk does for a
    checkout nobody opened.

    THE ROBOT'S TASKS (#5351). A checkout that passes is no guard while the task runs somewhere else: a
    Code-tab task registered without a folder gives each run a scratch folder, where the store repo's
    plugins are not enabled, so none of their hooks or session checks load. So the check reads the
    desktop app's task registry (claude-code-sessions\<account>\<org>\scheduled-tasks.json), picks the
    enabled bwj-asana-sweep tasks (by the marker place-scheduled-tasks writes, or by name), and requires
    each task's folder ('cwd', else 'userSelectedFolders') to be one of the checkouts judged above. No
    registry found is an [INFO], never a pass.

    THE ROBOT MARKER (#5365). DKJ_ROBOT_MACHINE=1 tells dkj-repo-workflow-bwj's reopen guard
    (hooks/guard-issue-reopen.ps1) that this machine is the robot, so a rejection round can reopen its
    issue without a question nobody is there to answer. Without it the unattended sweep stalls on that
    question. Only where it is set is printed, as for the API key.

    READ-ONLY. It reads ANTHROPIC_API_KEY and DKJ_ROBOT_MACHINE (this run's and the account's) and
    CLAUDE_CONFIG_DIR, asks
    claude, gh, git (the global name and email, and each store repo checkout's branch, trunk and status)
    and, on Windows, powercfg, looks for one folder, and reads two files of the Claude configuration: the
    plugin install records and the user-scope MCP servers (names and addresses only, never a secret
    printed), plus the desktop app's task registries and the prompt file each robot task names. It
    writes nothing, and makes no network call: gh is read through 'gh auth status', which
    reads the keyring, and no checkout is fetched. So it sees that an Asana MCP server is configured, and
    cannot see whether its sign-in still works; and it reads a checkout's trunk as the checkout last
    fetched it.

    Verdicts: [ERROR] a requirement this machine misses (exit 1), [INFO] one worth knowing that does not
    stop the robot, [OK] met, [SKIP] not applicable here (the sleep check off Windows).

    Machine-level: it resolves no repo root, so it runs the same from any folder. Pure ASCII, per this
    repo's script-layer convention.

.PARAMETER FactsFile
    A JSON file holding the facts the checks judge, instead of reading them from this machine. For the
    test suite; a person never types this. Keys: ApiKeyScope ('process', 'user' or ''), ClaudeVersion,
    GhLogin, GitName, GitEmail, MarketplaceDir (bool), MissingPlugins (string array), AsanaMcp (the
    server's name, or ''), RobotMarkerScope ('process', 'user' or ''), IsWindows (bool), StandbyAcSeconds (int; -1 when it could not be read),
    Checkouts (an array of objects: Path, IsRepo (bool), Branch, Trunk, Dirty (int; -1 when it could not
    be read), MissingPlugins (string array)), RobotTasks (an array of objects: Name, Folder ('' for none);
    null when no task registry was read).

.PARAMETER Checkout
    The store repo checkouts the robot works in, as folder paths. Without it they are read from
    dkj-repo-workflow-bwj's install records. A comma list is split, because powershell -File binds it as
    one string.

.EXAMPLE
    ./scripts/task/check-robot-machine.ps1

.EXAMPLE
    ./scripts/task/check-robot-machine.ps1 -Checkout C:\robot\store-a,C:\robot\store-b
#>
[CmdletBinding()]
param(
    [string]$FactsFile = '',
    [string[]]$Checkout = @()
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# The source-repo guard, wired the way every shared entry point wires it.
$guardLib = Join-Path $PSScriptRoot '..\lib\source-repo-guard-lib.ps1'
if (Test-Path -LiteralPath $guardLib -PathType Leaf) { . $guardLib; Assert-OwnCopy -ScriptPath $PSCommandPath }

. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\git-identity-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\plugin-payload-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\trunk-sync-lib.ps1')

$script:errors = 0
$script:infos = 0

# The marketplace this workflow's plugins come from; the robot needs its clone to load them.
$MarketplaceName = 'dkj-marketplace'

# The plugins the robot's scheduled task (bwj-asana-sweep) runs its skills from.
$RequiredPlugins = @('dkj-repo-workflow', 'dkj-repo-workflow-bwj')

function Get-ApiKeyScope {
    <# Where ANTHROPIC_API_KEY is set: 'process' (this run sees it), 'user' (set for the account, so a
       newly started Claude Code or Desktop app sees it), or ''. Never returns the value. #>
    if ([Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY', 'Process')) { return 'process' }
    if ([Environment]::GetEnvironmentVariable('ANTHROPIC_API_KEY', 'User')) { return 'user' }
    return ''
}

function Get-RobotMarkerScope {
    <# Where DKJ_ROBOT_MACHINE is set to 1: 'process', 'user', or ''. The reopen guard reads it (#5365). #>
    if ([Environment]::GetEnvironmentVariable('DKJ_ROBOT_MACHINE', 'Process') -eq '1') { return 'process' }
    if ([Environment]::GetEnvironmentVariable('DKJ_ROBOT_MACHINE', 'User') -eq '1') { return 'user' }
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


function Get-PluginRecords {
    <# Every install record of the required plugins, as Plugin / Scope / ProjectPath. #>
    $plugins = Join-Path (Get-ClaudeConfigRoot) 'plugins'
    foreach ($p in $RequiredPlugins) {
        foreach ($e in @((Get-PluginRegistryEntries -PluginsHome $plugins -Plugin $p -Marketplace $MarketplaceName).Entries)) {
            $scope = if ($e.PSObject.Properties['scope']) { [string]$e.scope } else { '' }
            $path = if ($e.PSObject.Properties['projectPath']) { [string]$e.projectPath } else { '' }
            [pscustomobject]@{ Plugin = $p; Scope = $scope; ProjectPath = $path }
        }
    }
}

function ConvertTo-PathKey {
    param([string]$Path)
    return ($Path -replace '/', '\').TrimEnd('\').ToLowerInvariant()
}

function Get-CheckoutPaths {
    <# -Checkout where given, else the distinct project paths of dkj-repo-workflow-bwj's records. #>
    param([object[]]$Records)
    $named = @($Checkout | ForEach-Object { ([string]$_) -split ',' } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
    $candidates = if ($named.Count -gt 0) { $named } else {
        @($Records | Where-Object { $_.Plugin -eq 'dkj-repo-workflow-bwj' -and $_.Scope -ne 'user' -and $_.ProjectPath } | ForEach-Object { $_.ProjectPath })
    }
    $seen = @{}
    foreach ($c in $candidates) {
        $key = ConvertTo-PathKey $c
        if (-not $seen.ContainsKey($key)) { $seen[$key] = $c.TrimEnd('\', '/') }
    }
    $paths = [string[]]@($seen.Values)
    if ($paths.Count -gt 1) { [array]::Sort($paths, [System.StringComparer]::OrdinalIgnoreCase) }
    return $paths
}

function Get-CheckoutFacts {
    <# What the robot needs to know about one store repo checkout. Git runs without the repo's own
       hooks and fsmonitor (Get-TrunkSyncGitPrefix), and nothing is fetched. #>
    param([string]$Path, [object[]]$Records)
    $script:TrunkSyncPrefix = @(Get-TrunkSyncGitPrefix -NoRepoHooks)
    $fact = [pscustomobject]@{ Path = $Path; IsRepo = $false; Branch = ''; Trunk = ''; Dirty = -1; MissingPlugins = @() }

    $key = ConvertTo-PathKey $Path
    $fact.MissingPlugins = @($RequiredPlugins | Where-Object {
            $p = $_
            -not @($Records | Where-Object { $_.Plugin -eq $p -and ($_.Scope -eq 'user' -or ($_.ProjectPath -and (ConvertTo-PathKey $_.ProjectPath) -eq $key)) })
        })

    if (-not (Test-Path -LiteralPath $Path -PathType Container)) { return $fact }
    $probe = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Path) + $script:TrunkSyncPrefix + @('rev-parse', '--is-inside-work-tree', '--show-cdup')) -DiscardStderr -TimeoutSeconds 15
    $lines = @(@($probe.Output) | ForEach-Object { "$_".Trim() } | Where-Object { $_ })
    if (-not (Test-NativeExitMeasured -Capture $probe) -or $probe.ExitCode -ne 0 -or $lines.Count -ne 1 -or $lines[0] -ne 'true') { return $fact }
    $fact.IsRepo = $true

    $fact.Branch = Get-TrunkSyncGitLine -Path $Path -GitArgs @('branch', '--show-current')
    $trunk = (Get-TrunkSyncGitLine -Path $Path -GitArgs @('symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD')) -replace '^origin/', ''
    $fact.Trunk = if ($trunk) { $trunk } else { 'main' }

    $status = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $Path) + $script:TrunkSyncPrefix + @('status', '--porcelain')) -DiscardStderr -TimeoutSeconds 15
    if ((Test-NativeExitMeasured -Capture $status) -and $status.ExitCode -eq 0) {
        $fact.Dirty = @(@($status.Output) | Where-Object { "$_".Trim() }).Count
    }
    return $fact
}

function ConvertFrom-ClaudeUserConfig {
    <# .claude.json as nested dictionaries. Its 'projects' map is keyed by path and can hold the same path
       in two casings, which Windows PowerShell 5.1's ConvertFrom-Json refuses, so 5.1 reads it with the
       .NET Framework reader and 7 with -AsHashtable. #>
    param([string]$Json)
    if ($PSVersionTable.PSVersion.Major -ge 6) { return ($Json | ConvertFrom-Json -AsHashtable) }
    Add-Type -AssemblyName System.Web.Extensions
    $reader = New-Object System.Web.Script.Serialization.JavaScriptSerializer
    $reader.MaxJsonLength = [Math]::Max(1, $Json.Length)
    return $reader.DeserializeObject($Json)
}

function Get-AsanaMcpName {
    <# The name of the user-scope MCP server that points at Asana, or '' when there is none or the file
       cannot be read. Matched on the address, not the name, which is free to choose. #>
    $file = if ($env:CLAUDE_CONFIG_DIR) { Join-Path $env:CLAUDE_CONFIG_DIR '.claude.json' } else { Join-Path (Get-UserClaudeHome) '.claude.json' }
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return '' }
    try { $config = ConvertFrom-ClaudeUserConfig -Json (Get-Content -LiteralPath $file -Raw -Encoding UTF8) } catch { return '' }
    if ($config -isnot [System.Collections.IDictionary]) { return '' }
    $servers = $config['mcpServers']
    if ($servers -isnot [System.Collections.IDictionary]) { return '' }
    foreach ($name in @($servers.Keys)) {
        $server = $servers[$name]
        if ($server -isnot [System.Collections.IDictionary]) { continue }
        # 'url' for a remote server, 'args' for a local bridge to it.
        $address = (@($server['url']) + @($server['args'])) -join ' '
        if ($address -match '(?i)https://mcp\.asana\.com/') { return [string]$name }
    }
    return ''
}

function Get-DesktopTaskRegistries {
    <# Every Code-tab task registry of the Claude desktop app on this machine: the scheduled-tasks.json
       under claude-code-sessions\<account>\<org>\. The MSIX install keeps it under
       %LOCALAPPDATA%\Packages\Claude_<id>\LocalCache\Roaming\Claude, the other installs under
       %APPDATA%\Claude (macOS: ~/Library/Application Support/Claude). The Cowork twin under
       local-agent-mode-sessions is not read: that side runs in a sandbox and creates only cloud tasks. #>
    $roots = @()
    if ($env:LOCALAPPDATA) {
        $packages = Join-Path $env:LOCALAPPDATA 'Packages'
        if (Test-Path -LiteralPath $packages -PathType Container) {
            $roots += @(Get-ChildItem -LiteralPath $packages -Directory -Filter 'Claude_*' -ErrorAction SilentlyContinue |
                    ForEach-Object { Join-Path $_.FullName 'LocalCache\Roaming\Claude' })
        }
    }
    if ($env:APPDATA) { $roots += (Join-Path $env:APPDATA 'Claude') }
    $home_ = Get-UserClaudeHome
    if ($home_) { $roots += (Join-Path $home_ 'Library/Application Support/Claude') }
    foreach ($root in $roots) {
        $sessions = Join-Path $root 'claude-code-sessions'
        if (-not (Test-Path -LiteralPath $sessions -PathType Container)) { continue }
        foreach ($account in @(Get-ChildItem -LiteralPath $sessions -Directory -ErrorAction SilentlyContinue)) {
            foreach ($org in @(Get-ChildItem -LiteralPath $account.FullName -Directory -ErrorAction SilentlyContinue)) {
                $file = Join-Path $org.FullName 'scheduled-tasks.json'
                if (Test-Path -LiteralPath $file -PathType Leaf) { $file }
            }
        }
    }
}

function Test-RobotTaskEntry {
    <# Whether a Desktop task entry is the robot's sweep: its prompt file ends with the marker
       place-scheduled-tasks writes for bwj-asana-sweep, whatever the task is named (one per store repo),
       or, for a task registered without that command, its name starts with bwj-asana-sweep. #>
    param([object]$Entry)
    $name = if ($Entry.PSObject.Properties['name']) { [string]$Entry.name } else { '' }
    if ($name -like 'bwj-asana-sweep*') { return $true }
    $file = if ($Entry.PSObject.Properties['filePath']) { [string]$Entry.filePath } else { '' }
    # The path comes from the app's registry: a network path is never opened (on Windows that hands the
    # account's NTLM hash to its host), and only the file's tail is read, where the marker sits.
    if (-not $file -or $file -match '^[\\/]{2}' -or -not [System.IO.Path]::IsPathRooted($file)) { return $false }
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { return $false }
    $text = ''
    $stream = $null
    try {
        $stream = [System.IO.File]::OpenRead($file)
        $take = [int][Math]::Min($stream.Length, 512)
        [void]$stream.Seek(-$take, [System.IO.SeekOrigin]::End)
        $buffer = New-Object byte[] $take
        $got = $stream.Read($buffer, 0, $take)
        $text = [System.Text.Encoding]::UTF8.GetString($buffer, 0, $got)
    } catch {
        return $false
    } finally {
        if ($stream) { $stream.Dispose() }
    }
    return ($text -match '<!-- placed by dkj-repo-workflow scheduled-tasks: bwj-asana-sweep -->\s*\z')
}

function Get-RobotTasks {
    <# The enabled robot tasks the Desktop app has registered, as Name / Folder, or $null when no
       registry could be read (so the verdict says it did not look, never that it found nothing).

       WHICH FIELD HOLDS THE FOLDER (#5351). The app's validator knows two: 'cwd' and
       'userSelectedFolders'. Which one a Code-tab task with a folder fills was not measured, so both
       are read, 'cwd' first. A task with neither gets a scratch folder per run, where the store repo's
       plugins, and so their hooks and session checks, never load. #>
    $files = @(Get-DesktopTaskRegistries)
    if ($files.Count -eq 0) { return $null }
    $read = 0
    $tasks = @()
    foreach ($file in $files) {
        try { $registry = Get-Content -LiteralPath $file -Raw -Encoding UTF8 | ConvertFrom-Json } catch { continue }
        $read++
        if (-not $registry -or -not $registry.PSObject.Properties['scheduledTasks']) { continue }
        foreach ($entry in @($registry.scheduledTasks | Where-Object { $_ })) {
            if ($entry.PSObject.Properties['enabled'] -and $entry.enabled -eq $false) { continue }
            if (-not (Test-RobotTaskEntry -Entry $entry)) { continue }
            $folder = ''
            if ($entry.PSObject.Properties['cwd'] -and [string]$entry.cwd) { $folder = [string]$entry.cwd }
            elseif ($entry.PSObject.Properties['userSelectedFolders']) {
                $first = @($entry.userSelectedFolders | Where-Object { [string]$_ }) | Select-Object -First 1
                if ($first) { $folder = [string]$first }
            }
            $name = if ($entry.PSObject.Properties['name']) { [string]$entry.name } else { '' }
            $tasks += [pscustomobject]@{ Name = $name; Folder = $folder }
        }
    }
    if ($read -eq 0) { return $null }
    return , $tasks
}

function Get-MachineFacts {
    $onWindows = ($env:OS -eq 'Windows_NT')
    $marketDir = Join-Path (Get-ClaudeConfigRoot) (Join-Path 'plugins\marketplaces' $MarketplaceName)
    $records = @(Get-PluginRecords)
    $checkouts = @(Get-CheckoutPaths -Records $records | ForEach-Object { Get-CheckoutFacts -Path $_ -Records $records })
    return [pscustomobject]@{
        ApiKeyScope      = Get-ApiKeyScope
        ClaudeVersion    = Get-NativeFirstLine -FilePath 'claude' -Arguments @('--version')
        GhLogin          = Get-ActiveGhAccount
        # --global, not the effective config of whatever folder this runs in: a repo's local identity
        # would pass here and be absent in every other folder the robot works in.
        GitName          = Get-NativeFirstLine -FilePath 'git' -Arguments @('config', '--global', 'user.name')
        GitEmail         = Get-NativeFirstLine -FilePath 'git' -Arguments @('config', '--global', 'user.email')
        MarketplaceDir   = [bool](Test-Path -LiteralPath $marketDir -PathType Container)
        # Whichever checkout a record is for.
        MissingPlugins   = @($RequiredPlugins | Where-Object { $p = $_; -not @($records | Where-Object { $_.Plugin -eq $p }) })
        AsanaMcp         = Get-AsanaMcpName
        RobotMarkerScope = Get-RobotMarkerScope
        IsWindows        = $onWindows
        StandbyAcSeconds = if ($onWindows) { Get-StandbyAcSeconds } else { -1 }
        Checkouts        = $checkouts
        RobotTasks       = Get-RobotTasks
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

# 3. GitHub -- the issues and branches live there.
if ([string]$facts.GhLogin) { Write-Ok "gh: signed in as '$([string]$facts.GhLogin)'. Every claim, branch and comment the robot makes carries this account." }
else { Write-Failure 'gh: no signed-in GitHub account. Run gh auth login with the account the robot works under.' }

# 4. Git identity -- the robot commits.
if ([string]$facts.GitName -and [string]$facts.GitEmail) { Write-Ok "git: commits as '$([string]$facts.GitName)'." }
else { Write-Failure 'git: the global user.name or user.email is not set. Set both with git config --global, matching the gh account.' }

# 5. The plugins -- the sweep and its scripts come from the marketplace.
if ([bool]$facts.MarketplaceDir) { Write-Ok "plugins: the $MarketplaceName marketplace is cloned on this machine." }
else { Write-Failure "plugins: no $MarketplaceName marketplace clone. Run claude plugin marketplace add DKJ-Solutions/$MarketplaceName, then install the plugins." }

# 6. The plugins the robot's scheduled task runs.
$missing = @($facts.MissingPlugins | Where-Object { $_ })
if ($missing.Count -eq 0) { Write-Ok "sweep-plugins: $($RequiredPlugins -join ' and ') are installed on this machine." }
else { Write-Failure "sweep-plugins: not installed on this machine: $($missing -join ', '). Install each from the store repo's checkout: claude plugin install <plugin>@$MarketplaceName --scope project." }

# 7. Asana -- the board is the robot's only intake.
if ([string]$facts.AsanaMcp) { Write-Ok "asana-mcp: the user-scope server '$(Format-SafeToken ([string]$facts.AsanaMcp))' points at Asana. Whether its sign-in still works is not read here." }
else { Write-Failure 'asana-mcp: no user-scope MCP server points at https://mcp.asana.com/. The robot reads its cards through it, and a claude.ai connector does not load while ANTHROPIC_API_KEY is set. Add one with claude mcp add --scope user; the robot-machine page has the line.' }

# 8. Staying awake -- a scheduled task does not run on a sleeping machine.
if (-not [bool]$facts.IsWindows) {
    Write-Skip 'sleep: not read off Windows -- make sure this machine does not sleep while it is the robot.'
} else {
    $standby = [int]$facts.StandbyAcSeconds
    if ($standby -eq 0) { Write-Ok 'sleep: never sleeps on AC power.' }
    elseif ($standby -lt 0) { Write-Info 'sleep: the AC sleep timeout could not be read. A scheduled task does not run while the machine sleeps.' }
    else { Write-Info "sleep: sleeps after $([int]($standby / 60)) minute(s) on AC power, and a scheduled task does not run while it sleeps. powercfg /change standby-timeout-ac 0 keeps it awake." }
}

# 9. The store repo checkouts -- the sweep runs in each one, and stops on one that is not ready.
$checkoutFacts = @(if ($facts.PSObject.Properties['Checkouts']) { $facts.Checkouts | Where-Object { $_ } })
if ($checkoutFacts.Count -eq 0) {
    Write-Failure 'checkout: no store repo checkout found. The robot runs bwj-asana-sweep in a checkout of each store repo: clone each one, install dkj-repo-workflow and dkj-repo-workflow-bwj from it with --scope project, or name the checkouts with -Checkout.'
}
foreach ($c in $checkoutFacts) {
    $path = [string]$c.Path
    $problems = @()
    if (-not [bool]$c.IsRepo) {
        $problems += 'it is not a git checkout (clone the store repo there)'
    } else {
        $trunk = [string]$c.Trunk
        if ([string]$c.Branch -ne $trunk) {
            $on = if ([string]$c.Branch) { "on '$(Format-SafeToken ([string]$c.Branch))'" } else { 'on a detached HEAD' }
            $problems += "it is $on, not on its trunk '$(Format-SafeToken $trunk)'"
        }
        $dirty = [int]$c.Dirty
        if ($dirty -lt 0) { $problems += 'its status could not be read' }
        elseif ($dirty -gt 0) { $problems += "it has $dirty uncommitted or untracked file(s)" }
    }
    $missingHere = @($c.MissingPlugins | Where-Object { $_ })
    if ($missingHere.Count -gt 0) { $problems += "not installed for this path: $($missingHere -join ', ')" }

    if ($problems.Count -eq 0) { Write-Ok "checkout: $path is clean, on its trunk '$(Format-SafeToken ([string]$c.Trunk))', with both plugins installed." }
    else { Write-Failure "checkout: $path -- $($problems -join '; '). The sweep changes nothing in a checkout that is off its trunk or has changes." }
}

# 10. The robot's own tasks -- each must run IN a checkout judged above (#5351). A task with no folder runs
#     in a scratch folder, where the store repo's plugins are not enabled, so none of their hooks or
#     session checks load and the run is unguarded with nothing to say so.
$tasksRead = [bool]($facts.PSObject.Properties['RobotTasks'] -and $null -ne $facts.RobotTasks)
if (-not $tasksRead) {
    Write-Info 'robot-task: no Claude desktop task registry was found (claude-code-sessions\...\scheduled-tasks.json), so the folder of the bwj-asana-sweep task is not read. Check by hand that each one runs in a store repo checkout.'
} else {
    $robotTasks = @($facts.RobotTasks | Where-Object { $_ })
    $checkoutKeys = @($checkoutFacts | ForEach-Object { ConvertTo-PathKey ([string]$_.Path) })
    if ($robotTasks.Count -eq 0) {
        Write-Info 'robot-task: no enabled bwj-asana-sweep task is registered in the desktop app''s Code tab yet. Register one per store repo, with that repo''s checkout as its folder.'
    }
    foreach ($t in $robotTasks) {
        $name = Format-SafeToken ([string]$t.Name)
        $folder = [string]$t.Folder
        if (-not $folder) {
            Write-Failure "robot-task: '$name' has no folder, so each run gets a scratch folder where none of the plugins' hooks or session checks load. Edit the task in the Code tab and set its folder to the store repo checkout."
        } elseif ($checkoutKeys -notcontains (ConvertTo-PathKey $folder)) {
            Write-Failure "robot-task: '$name' runs in $(Format-SafePathToken $folder), which is not one of the store repo checkouts above. The plugins' hooks load only in a checkout that enables them: set the task's folder to that checkout."
        } else {
            Write-Ok "robot-task: '$name' runs in $(Format-SafePathToken $folder), one of the store repo checkouts above (its own verdict is the checkout line)."
        }
    }
}

# 11. The robot marker -- the reopen guard asks a person unless it knows this is the robot (#5365).
$markerScope = if ($facts.PSObject.Properties['RobotMarkerScope']) { [string]$facts.RobotMarkerScope } else { '' }
switch ($markerScope) {
    'process' { Write-Ok 'robot-marker: DKJ_ROBOT_MACHINE=1 is set for this run, so the reopen guard lets a rejection round reopen its issue.' }
    'user'    { Write-Ok 'robot-marker: DKJ_ROBOT_MACHINE=1 is set for this account; a Claude Code or Desktop app started after it was set sees it.' }
    default   { Write-Failure 'robot-marker: DKJ_ROBOT_MACHINE is not set to 1. Without it the reopen guard asks a person before a rejection round reopens an issue, and the unattended sweep stalls on that question. Set it as a user environment variable (System Properties > Environment Variables) on the robot''s Windows account only, and restart Claude.' }
}

Write-CheckSummary
