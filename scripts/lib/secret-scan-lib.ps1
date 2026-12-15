<#
.SYNOPSIS
    The secret scan of a branch's own commits (issue #5116): a pinned gitleaks binary, fetched and
    verified per machine, run over merge-base..HEAD with a repo-owned allowlist.

.DESCRIPTION
    WHY IT EXISTS. Nothing in this workflow scanned for secrets: a consumer kept tokens out of the tree by
    .gitignore and discipline alone, and several keep a token or an .env file near the tree. A comparison
    with a repo outside the workflow (December 14, 2026) found it runs gitleaks on every PR, after it had
    once exposed a token publicly and had to rotate it. So the scan is a standard step of the gate that
    open-pr runs (Invoke-WorkflowGates, gate-lib.ps1) and of this repo's CI.

    WHY GITLEAKS, AND WHY PINNED. Chosen by the owner on #5116 over a hand-written PowerShell pattern scan:
    gitleaks carries a maintained rule set plus entropy checks, which a pattern list kept here would not.
    Its cost is that it is an external binary, so it is fetched from the project's GitHub release at ONE
    version and accepted only when the archive's SHA-256 equals the value written below. A new version is a
    deliberate edit to Get-GitleaksPin, never a "latest" lookup, so a compromised or retagged release cannot
    reach a runner or a machine on its own. No Docker, on any platform.

    WHAT IT SCANS. The branch's own commits: merge-base(HEAD, origin/<trunk>)..HEAD. Not the full history,
    which keeps the gate under a second on an ordinary branch (measured: 468 commits in 0.4s on this
    repo). A HEAD already on the trunk has nothing of its own to scan, and says so.

    THE ALLOWLIST IS A SEAM. Get-SecretScanAllowlist in the repo's own scripts/repo-config.ps1 returns
    entries, each with a Reason:
        @{ DisableRule = '<gitleaks rule id>'; Reason = '...' }
        @{ Paths = @('<regex>'); Regexes = @('<regex>'); Rules = @('<rule id>'); Reason = '...' }
    The first switches a rule off; the second is a gitleaks [[allowlists]] block (Paths and/or Regexes,
    optionally only for the named Rules). A .gitleaksignore at the repo root (finding fingerprints) and an
    inline `gitleaks:allow` comment are honoured too, as gitleaks itself defines them.

    WHAT IT PRINTS. Never the secret: gitleaks runs with --redact, and the report fields printed here are
    the rule, the file, the line, the commit and the fingerprint. The file and the rule come from the
    commits being scanned, so they pass through Get-DisplayPath / Get-DisplayRef (ref-print-lib.ps1).

    Needs ref-print-lib.ps1, command-probe-lib.ps1, trunk-base-lib.ps1 (the range's base, #5121), hash-hex-lib.ps1 and native-capture-lib.ps1, loaded from this file's own directory when the
    caller has not loaded them already. Pure ASCII, per this repo's script-layer convention.
#>

if (-not (Get-Command -Name Test-FunctionDefined -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'command-probe-lib.ps1') }
if (-not (Get-Command -Name Resolve-TrunkMergeBase -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'trunk-base-lib.ps1') }
if (-not (Get-Command -Name Get-DisplayPath -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'ref-print-lib.ps1') }
if (-not (Get-Command -Name Get-Sha256Hex -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'hash-hex-lib.ps1') }
if (-not (Get-Command -Name Invoke-NativeCapture -CommandType Function -ErrorAction SilentlyContinue)) { . (Join-Path $PSScriptRoot 'native-capture-lib.ps1') }

function Get-GitleaksPin {
    <# The one version this workflow runs, and the SHA-256 of each release archive it accepts. The hashes
       are copied from gitleaks_<version>_checksums.txt of that release. To move the pin, change all of
       this together, in one commit, from that file. #>
    [pscustomobject]@{
        Version = '8.30.1'
        Assets  = [ordered]@{
            'windows-x64'  = [pscustomobject]@{ Name = 'gitleaks_8.30.1_windows_x64.zip';    Sha256 = 'd29144deff3a68aa93ced33dddf84b7fdc26070add4aa0f4513094c8332afc4e' }
            'linux-x64'    = [pscustomobject]@{ Name = 'gitleaks_8.30.1_linux_x64.tar.gz';   Sha256 = '551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb' }
            'linux-arm64'  = [pscustomobject]@{ Name = 'gitleaks_8.30.1_linux_arm64.tar.gz'; Sha256 = 'e4a487ee7ccd7d3a7f7ec08657610aa3606637dab924210b3aee62570fb4b080' }
            'darwin-x64'   = [pscustomobject]@{ Name = 'gitleaks_8.30.1_darwin_x64.tar.gz';  Sha256 = 'dfe101a4db2255fc85120ac7f3d25e4342c3c20cf749f2c20a18081af1952709' }
            'darwin-arm64' = [pscustomobject]@{ Name = 'gitleaks_8.30.1_darwin_arm64.tar.gz'; Sha256 = 'b40ab0ae55c505963e365f271a8d3846efbc170aa17f2607f13df610a9aeb6a5' }
        }
    }
}

function Get-GitleaksPlatformKey {
    <# 'windows-x64', 'linux-arm64', ... for this machine, or '' where the pin carries no archive for it.
       Windows PowerShell 5.1 runs on Windows only, so the $IsLinux / $IsMacOS variables (pwsh 6+) are
       read only where they exist. #>
    $os = 'windows'
    $linux = Get-Variable -Name IsLinux -ValueOnly -ErrorAction SilentlyContinue
    $mac = Get-Variable -Name IsMacOS -ValueOnly -ErrorAction SilentlyContinue
    if ($linux) { $os = 'linux' } elseif ($mac) { $os = 'darwin' }
    $arch = ''
    try { $arch = "$([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture)".ToLowerInvariant() } catch { $arch = '' }
    if (-not $arch) { $arch = if ([Environment]::Is64BitOperatingSystem) { 'x64' } else { 'x86' } }
    $key = "$os-$arch"
    if ((Get-GitleaksPin).Assets.Contains($key)) { return $key }
    return ''
}

function Get-GitleaksCacheDir {
    <# Where the verified binary is kept, per version: DKJ_TOOLS_CACHE when set, else LOCALAPPDATA on
       Windows and ~/.cache elsewhere. Per user and per machine, never inside a repo. #>
    param([Parameter(Mandatory)][string]$Version)
    $root = "$env:DKJ_TOOLS_CACHE".Trim()
    if (-not $root) {
        if ($env:LOCALAPPDATA) { $root = Join-Path $env:LOCALAPPDATA 'dkj\tools' }
        else { $root = Join-Path (Join-Path $HOME '.cache') 'dkj/tools' }
    }
    return (Join-Path (Join-Path $root 'gitleaks') $Version)
}

function Get-FileSha256 {
    <# Lowercase hex SHA-256 of a file, through hash-hex-lib's Get-Sha256Hex (the one rendering, #2058). A
       release archive is a few MB, so reading it whole is fine. #>
    param([Parameter(Mandatory)][string]$Path)
    return (Get-Sha256Hex -Bytes ([System.IO.File]::ReadAllBytes($Path)))
}

function Resolve-GitleaksBinary {
    <#
        The path of a verified gitleaks binary at the pinned version, fetching it once per machine.
        Returns [pscustomobject]@{ Path; Source; Error } -- Source is 'cache' or 'download', and Path is
        '' with Error set when no verified binary could be had. Never throws.

        THE ARCHIVE IS VERIFIED BEFORE IT IS OPENED, and a mismatch deletes it and returns the error: an
        archive that does not hash to the pin is never extracted. The download, the check and the
        extraction all happen in a fresh temp directory of this run's own, so a concurrent run sharing
        the cache cannot swap the archive between the check and the extraction; only the extracted
        binary is then moved into the cache. A transient download failure is retried twice, because CI
        runs this -Strict and one bad response from the release host must not stop every merge.

        THE SIDECAR (gitleaks.sha256) DETECTS CORRUPTION, NOT TAMPERING. It records the hash of what was
        extracted from a verified archive, and a cached binary that no longer matches it is fetched
        again. Whoever can write the cache can rewrite both, but that is the account that runs the
        binary anyway.

        -DownloadScript replaces the download and -Pin the pin, for the suite; the script receives the URL
        and the target path, and a failing one is not retried.
    #>
    param(
        [string]$CacheDir = '',
        [string]$PlatformKey = '',
        [scriptblock]$DownloadScript = $null,
        [object]$Pin = $null,
        [int]$TimeoutSeconds = 120
    )
    $effectivePin = if ($null -ne $Pin) { $Pin } else { Get-GitleaksPin }
    $result = [pscustomobject]@{ Path = ''; Source = ''; Error = '' }
    if (-not $PlatformKey) { $PlatformKey = Get-GitleaksPlatformKey }
    if (-not $PlatformKey -or -not $effectivePin.Assets.Contains($PlatformKey)) {
        $result.Error = "no pinned gitleaks archive for this platform ($PlatformKey) -- the pin in secret-scan-lib.ps1 covers $(@($effectivePin.Assets.Keys) -join ', ')"
        return $result
    }
    $asset = $effectivePin.Assets[$PlatformKey]
    if (-not $CacheDir) { $CacheDir = Get-GitleaksCacheDir -Version $effectivePin.Version }
    $exeName = if ($PlatformKey -like 'windows-*') { 'gitleaks.exe' } else { 'gitleaks' }
    $exe = Join-Path $CacheDir $exeName
    $record = Join-Path $CacheDir 'gitleaks.sha256'

    if ((Test-Path -LiteralPath $exe -PathType Leaf) -and (Test-Path -LiteralPath $record -PathType Leaf)) {
        try {
            $expected = ([System.IO.File]::ReadAllText($record)).Trim()
            if ($expected -and (Get-FileSha256 -Path $exe) -eq $expected) {
                $result.Path = $exe; $result.Source = 'cache'
                return $result
            }
        } catch { }
    }

    $url = "https://github.com/gitleaks/gitleaks/releases/download/v$($effectivePin.Version)/$($asset.Name)"
    $stage = Join-Path ([System.IO.Path]::GetTempPath()) ('dkj-gitleaks-' + [guid]::NewGuid().ToString('N'))
    try {
        [void](New-Item -ItemType Directory -Path $stage -Force)
        $archive = Join-Path $stage $asset.Name
        $attempts = if ($DownloadScript) { 1 } else { 3 }
        $lastError = ''
        for ($attempt = 1; $attempt -le $attempts; $attempt++) {
            try {
                if ($DownloadScript) {
                    & $DownloadScript $url $archive
                } else {
                    try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
                    $oldProgress = $ProgressPreference
                    $ProgressPreference = 'SilentlyContinue'
                    try { Invoke-WebRequest -Uri $url -OutFile $archive -UseBasicParsing -TimeoutSec $TimeoutSeconds } finally { $ProgressPreference = $oldProgress }
                }
                $lastError = ''
                break
            } catch {
                $lastError = Format-SecretScanText -Value $_.Exception.Message
                if ($attempt -lt $attempts) { Start-Sleep -Seconds (3 * $attempt) }
            }
        }
        if ($lastError) {
            $result.Error = "the gitleaks download failed after $attempts attempt(s) ($lastError)"
            return $result
        }
        if (-not (Test-Path -LiteralPath $archive -PathType Leaf)) {
            $result.Error = 'the gitleaks download produced no archive'
            return $result
        }
        $actual = Get-FileSha256 -Path $archive
        if ($actual -ne $asset.Sha256) {
            $result.Error = "the downloaded $($asset.Name) hashes to $actual, not the pinned $($asset.Sha256) -- refused and deleted, nothing was extracted"
            return $result
        }
        $staged = Join-Path $stage $exeName
        try {
            if ($asset.Name -like '*.zip') {
                Add-Type -AssemblyName System.IO.Compression.FileSystem
                $zip = [System.IO.Compression.ZipFile]::OpenRead($archive)
                try {
                    $entry = $zip.Entries | Where-Object { $_.FullName -eq $exeName } | Select-Object -First 1
                    if (-not $entry) { throw "the archive carries no $exeName" }
                    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $staged, $true)
                } finally { $zip.Dispose() }
            } else {
                $tarRun = Invoke-NativeCapture -FilePath 'tar' -Arguments @('-xzf', $archive, '-C', $stage, $exeName)
                if ($tarRun.ExitCode -ne 0) { throw "tar exited $($tarRun.ExitCode)" }
                $chmodRun = Invoke-NativeCapture -FilePath 'chmod' -Arguments @('+x', $staged)
                if ($chmodRun.ExitCode -ne 0) { throw "chmod exited $($chmodRun.ExitCode)" }
            }
            $stagedHash = Get-FileSha256 -Path $staged
            [void](New-Item -ItemType Directory -Path $CacheDir -Force)
            # A CONCURRENT RUN MAY HAVE PLACED THE SAME BINARY MEANWHILE, and may be executing it, so a
            # matching binary already in place is used rather than overwritten.
            $inPlace = (Test-Path -LiteralPath $exe -PathType Leaf) -and ((Get-FileSha256 -Path $exe) -eq $stagedHash)
            if (-not $inPlace) { Move-Item -LiteralPath $staged -Destination $exe -Force }
            [System.IO.File]::WriteAllText($record, $stagedHash)
        } catch {
            $result.Error = "the verified archive could not be extracted ($(Format-SecretScanText -Value $_.Exception.Message))"
            return $result
        }
        $result.Path = $exe; $result.Source = 'download'
        return $result
    } catch {
        $result.Error = "the gitleaks fetch failed ($(Format-SecretScanText -Value $_.Exception.Message))"
        return $result
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Format-SecretScanText {
    <# A one-line, control-free rendering of text this lib did not write (an exception message). #>
    param([AllowEmptyString()][string]$Value)
    $t = ($Value -replace '\p{C}', ' ' -replace '\s+', ' ').Trim()
    if ($t.Length -gt 200) { $t = $t.Substring(0, 200) + '...' }
    return $t
}

function Invoke-SecretScanGit {
    <# One git read for this lib and its gate script: the trimmed first line of stdout, or $null when git
       exits non-zero. Through Invoke-NativeCapture -DiscardStderr, because a bare `2>$null` on a native
       call under a caller's ErrorActionPreference 'Stop' turns git's stderr into a terminating error on
       Windows PowerShell 5.1 (the repo-wide guard in shared-scripts.tests.ps1). #>
    param([Parameter(Mandatory)][string]$RepoRoot, [Parameter(Mandatory)][string[]]$GitArgs)
    $run = Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $RepoRoot) + $GitArgs) -DiscardStderr
    if ($run.ExitCode -ne 0) { return $null }
    $first = @($run.Output | Where-Object { "$_".Trim() }) | Select-Object -First 1
    if ($null -eq $first) { return '' }
    return "$first".Trim()
}

function Get-SecretScanBase {
    <#
        The commit the scan starts after: merge-base(HEAD, origin/<trunk>), falling back to the local
        trunk. Returns [pscustomobject]@{ Base; Head; Trunk; Reason } -- Base '' with Reason when no trunk
        ref exists to measure against, and Base equal to Head when HEAD has no commits of its own.
        The trunk is Get-TrunkBranchName's answer where the repo defines it, else 'main'.
    #>
    param([Parameter(Mandatory)][string]$RepoRoot)
    $out = [pscustomobject]@{ Base = ''; Head = ''; Trunk = ''; Reason = '' }
    $head = Invoke-SecretScanGit -RepoRoot $RepoRoot -GitArgs @('rev-parse', '--verify', '--quiet', 'HEAD^{commit}')
    if (-not $head) { $out.Reason = 'HEAD does not name a commit'; return $out }
    $out.Head = $head
    # The base and merge-base rule is trunk-base-lib's (#5121), shared with the gate's changed-path read.
    $resolved = Resolve-TrunkMergeBase -RepoRoot $RepoRoot
    if (-not $resolved.Base) { $out.Reason = "$($resolved.Reason) to measure the branch against"; return $out }
    if (-not $resolved.MergeBase) { $out.Reason = "HEAD shares no history with '$($resolved.Base)'"; return $out }
    $out.Base = $resolved.MergeBase; $out.Trunk = $resolved.Base
    return $out
}

function Get-SecretScanAllowlistEntries {
    <# The repo's Get-SecretScanAllowlist answer, validated. Returns @{ Entries; Problems }: an entry
       without a Reason, with no condition, or with a value a TOML literal string cannot carry (a single
       quote or a line break) is a Problem and is not used -- the scan then runs stricter, never looser. #>
    $entries = @(); $problems = @()
    if (-not (Test-FunctionDefined 'Get-SecretScanAllowlist')) { return [pscustomobject]@{ Entries = @(); Problems = @() } }
    $raw = @()
    try { $raw = @(Get-SecretScanAllowlist) } catch { return [pscustomobject]@{ Entries = @(); Problems = @("Get-SecretScanAllowlist threw ($(Format-SecretScanText -Value $_.Exception.Message))") } }
    $i = 0
    foreach ($e in $raw) {
        $i++
        if ($null -eq $e) { continue }
        $get = { param($k) if ($e -is [System.Collections.IDictionary]) { if ($e.Contains($k)) { $e[$k] } } elseif ($e.PSObject.Properties[$k]) { $e.$k } }
        $reason = "$(& $get 'Reason')".Trim()
        $disable = "$(& $get 'DisableRule')".Trim()
        $paths = @(& $get 'Paths' | Where-Object { "$_".Trim() } | ForEach-Object { "$_" })
        $regexes = @(& $get 'Regexes' | Where-Object { "$_".Trim() } | ForEach-Object { "$_" })
        $rules = @(& $get 'Rules' | Where-Object { "$_".Trim() } | ForEach-Object { "$_".Trim() })
        if (-not $reason) { $problems += "entry $i has no Reason -- not used"; continue }
        $all = @($disable) + $paths + $regexes + $rules + @($reason)
        if (@($all | Where-Object { $_ -match "['\r\n]" }).Count -gt 0) { $problems += "entry $i carries a single quote or a line break -- not used"; continue }
        if ($disable) {
            $entries += [pscustomobject]@{ Kind = 'disable'; Rule = $disable; Paths = @(); Regexes = @(); Rules = @(); Reason = $reason }
        } elseif ($paths.Count -gt 0 -or $regexes.Count -gt 0) {
            $entries += [pscustomobject]@{ Kind = 'allow'; Rule = ''; Paths = $paths; Regexes = $regexes; Rules = $rules; Reason = $reason }
        } else {
            $problems += "entry $i names neither DisableRule nor Paths/Regexes -- not used"
        }
    }
    return [pscustomobject]@{ Entries = $entries; Problems = $problems }
}

function ConvertTo-GitleaksConfig {
    <# The gitleaks TOML for a set of validated entries: the built-in rules, minus the disabled ones, plus
       one [[allowlists]] block per allow entry. Values are TOML literal strings, which is why an entry
       carrying a single quote is refused upstream rather than escaped here. #>
    param([object[]]$Entries = @())
    $lit = { param($v) "'" + $v + "'" }
    $list = { param($vs) '[' + ((@($vs) | ForEach-Object { & $lit $_ }) -join ', ') + ']' }
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add("title = 'dkj-repo-workflow secret scan'")
    $lines.Add('[extend]')
    $lines.Add('useDefault = true')
    $disabled = @($Entries | Where-Object { $_.Kind -eq 'disable' } | ForEach-Object { $_.Rule } | Select-Object -Unique)
    if ($disabled.Count -gt 0) { $lines.Add('disabledRules = ' + (& $list $disabled)) }
    foreach ($e in @($Entries | Where-Object { $_.Kind -eq 'allow' })) {
        $lines.Add('')
        $lines.Add('[[allowlists]]')
        $lines.Add('description = ' + (& $lit $e.Reason))
        if (@($e.Rules).Count -gt 0) { $lines.Add('targetRules = ' + (& $list $e.Rules)) }
        if (@($e.Paths).Count -gt 0) { $lines.Add('paths = ' + (& $list $e.Paths)) }
        if (@($e.Regexes).Count -gt 0) { $lines.Add('regexes = ' + (& $list $e.Regexes)) }
    }
    return (($lines -join "`n") + "`n")
}

function Read-GitleaksReport {
    <# The findings in a gitleaks JSON report, as RuleID / File / StartLine / Commit / Fingerprint. The
       Secret and Match fields are never carried out of this function. A missing or empty report is no
       findings; an unparseable one throws, because a gate must not read garbage as clean. #>
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return @() }
    $text = [System.IO.File]::ReadAllText($Path)
    if (-not $text.Trim()) { return @() }
    $parsed = $text | ConvertFrom-Json
    return @(@($parsed) | Where-Object { $null -ne $_ } | ForEach-Object {
        [pscustomobject]@{
            RuleID      = "$($_.RuleID)"
            File        = "$($_.File)"
            StartLine   = "$($_.StartLine)"
            Commit      = "$($_.Commit)"
            Fingerprint = "$($_.Fingerprint)"
        }
    })
}

function Invoke-SecretScan {
    <#
        Runs gitleaks over Base..Head of RepoRoot and returns
        [pscustomobject]@{ Verdict; Findings; Message } -- Verdict 'clean', 'findings' or 'error'.
        -Binary is the gitleaks executable (Resolve-GitleaksBinary). -Entries the validated allowlist.
        -IgnoreRoot is the directory whose .gitleaksignore is honoured; it defaults to RepoRoot, and CI
        points it at the base ref's tree so a branch cannot add a fingerprint to its own scan (#5120).
        gitleaks is asked for exit code 2 on a finding, so its own ordinary failures (exit 1) cannot be
        mistaken for one, and the report is read either way: exit 2 with an empty report is an error.
    #>
    param(
        [Parameter(Mandatory)][string]$RepoRoot,
        [Parameter(Mandatory)][string]$Binary,
        [Parameter(Mandatory)][string]$Base,
        [string]$Head = 'HEAD',
        [object[]]$Entries = @(),
        [string]$IgnoreRoot = ''
    )
    if (-not $IgnoreRoot) { $IgnoreRoot = $RepoRoot }
    $work = Join-Path ([System.IO.Path]::GetTempPath()) ('dkj-secret-scan-' + [guid]::NewGuid().ToString('N'))
    [void](New-Item -ItemType Directory -Path $work -Force)
    try {
        $config = Join-Path $work 'gitleaks.toml'
        $report = Join-Path $work 'report.json'
        [System.IO.File]::WriteAllText($config, (ConvertTo-GitleaksConfig -Entries $Entries))
        # --text IN THE LOG OPTIONS (#5120): gitleaks reads `git log -p`, and a committed .gitattributes
        # marking a file `-diff` (or `binary`) turns its diff into "Binary files differ" -- measured: a
        # planted AWS key behind `* -diff` scanned clean. --text makes git print the content regardless.
        $gitleaksArgs = @('git', "--log-opts=--text $Base..$Head", '--config', $config, '--gitleaks-ignore-path', $IgnoreRoot,
            '--redact', '--no-banner', '--no-color', '--log-level', 'error', '--exit-code', '2',
            '--report-format', 'json', '--report-path', $report, $RepoRoot)
        $oldEap = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try { [void](& $Binary @gitleaksArgs 2>&1); $code = $LASTEXITCODE } finally { $ErrorActionPreference = $oldEap }
        if ($code -ne 0 -and $code -ne 2) {
            # ITS OWN OUTPUT IS NOT PRINTED: an error line from gitleaks or git may quote diff content, and
            # --redact governs the findings, not every log line. The exit code and the rerun line suffice.
            return [pscustomobject]@{ Verdict = 'error'; Findings = @(); Message = "gitleaks exited $code (its output is withheld, as it may quote the diff; rerun gitleaks git -v by hand to see it)" }
        }
        try { $findings = @(Read-GitleaksReport -Path $report) } catch {
            return [pscustomobject]@{ Verdict = 'error'; Findings = @(); Message = "the gitleaks report could not be read ($(Format-SecretScanText -Value $_.Exception.Message))" }
        }
        if ($code -eq 2 -and $findings.Count -eq 0) {
            return [pscustomobject]@{ Verdict = 'error'; Findings = @(); Message = 'gitleaks reported a leak and wrote no finding to its report' }
        }
        if ($findings.Count -gt 0) { return [pscustomobject]@{ Verdict = 'findings'; Findings = $findings; Message = '' } }
        return [pscustomobject]@{ Verdict = 'clean'; Findings = @(); Message = '' }
    } finally {
        Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Format-SecretScanFinding {
    <# One console line for a finding: rule, file:line, short commit, fingerprint -- each from the scanned
       commits, so each is rendered through the display guards, and never the secret. #>
    param([Parameter(Mandatory)][object]$Finding)
    $commit = "$($Finding.Commit)"
    if ($commit -match '^[0-9a-f]{7,40}$') { $commit = $commit.Substring(0, [Math]::Min(10, $commit.Length)) } else { $commit = '(commit?)' }
    $line = "$($Finding.StartLine)"
    if ($line -notmatch '^\d+$') { $line = '?' }
    return ('{0}  {1}:{2}  in {3}  fingerprint {4}' -f (Get-DisplayRef -Ref $Finding.RuleID), (Get-DisplayPath -Path $Finding.File), $line, $commit, (Get-DisplayRef -Ref $Finding.Fingerprint))
}
