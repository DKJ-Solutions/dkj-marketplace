<#
.SYNOPSIS
    Which scripts under a repo's scripts/ nothing uses any more (#4777): no hook, CI workflow, skill or
    other script names them, and no recorded run calls them.

.DESCRIPTION
    A script is a CANDIDATE when all of these hold:
    1. it is tracked under scripts/, has a script extension, and is not exempt by nature: the seam file
       scripts/repo-config.ps1 and test files (*.tests.ps1, anything under a tests/ or test/ folder)
       are run by name pattern or dot-sourced by every script, never named one by one;
    2. it is not in the repo's own Get-UnusedScriptAllowlist (scripts/repo-config.ps1), each entry
       @{ Path; Reason }, Path a -like glob against the repo-relative script path;
    3. no REFERENCE SOURCE names its file name: another script anywhere in the tree (tests and .psd1
       included), a page under a skills/ folder, a .github/workflows or .github/actions file, a
       .claude/settings*.json, a hooks.json, a package.json, a Makefile, a .pre-commit-config or a
       .husky hook. Prose docs (README, CHANGELOG, a manual) do not count: a doc mentioning a script does
       not run it. A reference counts by file name, case-insensitively, not by path, so a mention under
       another folder still counts -- that errs toward "used", the safe side for a check that proposes
       deletions;
    4. no RUN names it: Claude Code's own transcripts of this checkout and of its worktrees (a
       Bash/PowerShell tool call's "command" naming the file, in a transcript written in the last -Days
       days, 90 by default), and the shell history of this machine (PSReadLine, bash, zsh). Shell history
       carries no dates, so it counts as "absent from the last N commands" only.

    WHAT IT CANNOT SEE, so the owner decides and nothing is deleted for them: a script called through a
    glob or a name built at run time ("check-$x.ps1"), whose file name is never written out; a file name
    holding a character outside [A-Za-z0-9_.-] (a space, say) or a non-ASCII one, which the reference
    regex cannot produce; runs on another machine; and runs older than the transcripts the harness kept.
    Each reads as unused, and Get-UnusedScriptAllowlist is the answer for one that is not.

    scripts/repo-config.ps1 is DOT-SOURCED to read the allowlist, so its code runs at session start --
    the same trust every hook and the git-content check already give the repo's own seam file, and not a
    sandbox.

    WHY THE TRANSCRIPTS AND NOT A NEW HOOK. The issue proposed a PostToolUse hook logging every run of a
    script. Claude Code already writes that log, with dates: every tool call lands in the session's
    transcript under ~/.claude/projects/<checkout>/. A hook would cost every Bash/PowerShell call a
    process start to record what is already recorded. What the transcripts cannot do is reach back
    further than the harness keeps them (cleanupPeriodDays, 30 days by default), so the check says how
    far back they reached.

    THE COSTLY READS RUN ONLY FOR CANDIDATES. The reference scan reads the reference sources once (no
    per-script git grep: measured December 3, 2026 in the source repo, 166 scripts, one git grep each
    took 8.0 s; one pass over 819 sources 4.1 s). Transcripts and history are read only for the scripts
    the reference scan left, and only for their names.

    Read-only: nothing is deleted, moved or written. Pure ASCII (repo convention for .ps1).
#>

$script:UnusedScriptExtPattern = '\.(ps1|psm1|sh|bash|py|js|mjs|cjs|ts|bat|cmd)$'
# The lookbehind lets a match start only at the beginning of a name: without it the regex restarts at every
# character inside every word, measured 3.5 s against 1.0 s over the source repo's 819 reference sources.
$script:UnusedScriptNameRegex = New-Object System.Text.RegularExpressions.Regex(
    '(?<![a-z0-9_.-])[a-z0-9_.-]+\.(?:ps1|psm1|sh|bash|py|js|mjs|cjs|ts|bat|cmd)\b', 'Compiled')
# It runs on LOWER-CASED text, so a reference to Foo.PS1 counts: the same 15537 matches as IgnoreCase over
# the source repo's 835 sources, in 1.2 s against IgnoreCase's 2.6 s.
$script:UnusedScriptTestPattern = '(\.tests\.ps1$|(^|/)tests?/)'
$script:UnusedScriptMaxSourceBytes = 2MB
# A transcript or history file larger than this is skipped rather than read whole at session start.
$script:UnusedScriptMaxEvidenceBytes = 64MB

function ConvertFrom-UnusedScriptGitLine {
    <# core.quotePath=true wraps a non-ASCII path in quotes with octal escapes; the quotes go, the escapes stay. #>
    param([string]$Line)
    if ($Line.Length -ge 2 -and $Line.StartsWith('"') -and $Line.EndsWith('"')) { return $Line.Substring(1, $Line.Length - 2) }
    return $Line
}

function Get-UnusedScriptCandidates {
    <# The scripts the check weighs, from a `git ls-files` listing (repo-relative, forward slashes). #>
    param([AllowEmptyCollection()][string[]]$Files = @())
    return @($Files | Where-Object {
        $_ -and $_ -like 'scripts/*' -and $_ -match $script:UnusedScriptExtPattern -and
        $_ -notmatch $script:UnusedScriptTestPattern -and $_ -ne 'scripts/repo-config.ps1'
    } | Sort-Object)
}

function Get-UnusedScriptReferenceSources {
    <# The tracked files whose mention of a script means something runs it. #>
    param([AllowEmptyCollection()][string[]]$Files = @())
    return @($Files | Where-Object {
        $_ -and (
            $_ -match $script:UnusedScriptExtPattern -or
            $_ -match '\.psd1$' -or
            $_ -match '(^|/)skills/.+\.md$' -or
            $_ -like '.github/workflows/*' -or
            $_ -like '.github/actions/*' -or
            $_ -match '(^|/)\.claude/settings[^/]*\.json$' -or
            $_ -match '(^|/)hooks\.json$' -or
            $_ -match '(^|/)package\.json$' -or
            $_ -match '(^|/)(GNU)?[Mm]akefile$' -or
            $_ -match '(^|/)\.pre-commit-config\.ya?ml$' -or
            $_ -like '.husky/*')
    })
}

function Get-UnusedScriptReferences {
    <#
        Which script file names the given sources mention: a hashtable lower-case file name -> set of the
        sources naming it. -ReadText is the reader (the tests pass a fake); a source it cannot read is
        skipped rather than failing the check.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Sources = @(),
        [Parameter(Mandatory)][scriptblock]$ReadText
    )
    $refs = @{}
    foreach ($src in $Sources) {
        $text = $null
        try { $text = & $ReadText $src } catch { $text = $null }
        if (-not $text) { continue }
        foreach ($m in $script:UnusedScriptNameRegex.Matches($text.ToLowerInvariant())) {
            $k = $m.Value
            if (-not $refs.ContainsKey($k)) { $refs[$k] = New-Object 'System.Collections.Generic.HashSet[string]' }
            [void]$refs[$k].Add($src)
        }
    }
    return $refs
}

function Test-UnusedScriptReferenced {
    <# True when a source OTHER than the script itself names its file name. #>
    param([Parameter(Mandatory)][string]$Script, [Parameter(Mandatory)][hashtable]$References)
    $leaf = ([System.IO.Path]::GetFileName($Script)).ToLowerInvariant()
    if (-not $References.ContainsKey($leaf)) { return $false }
    return [bool](@($References[$leaf] | Where-Object { $_ -ne $Script }).Count)
}

function Test-UnusedScriptAllowed {
    param([Parameter(Mandatory)][string]$Script, [AllowEmptyCollection()][object[]]$Allow = @())
    foreach ($a in $Allow) { if ($Script -like [string]$a.Path) { return $true } }
    return $false
}

function ConvertTo-UnusedScriptAllowlist {
    <# The repo's Get-UnusedScriptAllowlist, checked: @{ Ok; Entries; Problem }. Every entry has a Path and a Reason. #>
    param($Raw)
    if ($null -eq $Raw) { return @{ Ok = $true; Entries = @(); Problem = $null } }
    $entries = @()
    foreach ($e in @($Raw)) {
        if ($e -isnot [hashtable]) { return @{ Ok = $false; Entries = @(); Problem = 'every Get-UnusedScriptAllowlist entry is a hashtable: @{ Path; Reason }' } }
        if (-not $e.ContainsKey('Path') -or [string]::IsNullOrWhiteSpace([string]$e.Path)) { return @{ Ok = $false; Entries = @(); Problem = 'a Get-UnusedScriptAllowlist entry has no Path' } }
        if (-not $e.ContainsKey('Reason') -or [string]::IsNullOrWhiteSpace([string]$e.Reason)) { return @{ Ok = $false; Entries = @(); Problem = "the Get-UnusedScriptAllowlist entry for '$($e.Path)' has no Reason" } }
        $entries += $e
    }
    return @{ Ok = $true; Entries = $entries; Problem = $null }
}

function Read-UnusedScriptAllowlist {
    <# Get-UnusedScriptAllowlist from scripts/repo-config.ps1, read in a child scope. No file or no function: empty. #>
    param([Parameter(Mandatory)][string]$RepoRoot)
    $configPath = Join-Path $RepoRoot 'scripts/repo-config.ps1'
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) { return (ConvertTo-UnusedScriptAllowlist -Raw $null) }
    $raw = & {
        Set-StrictMode -Off
        $null = . $args[0] 6>$null
        if (@($ExecutionContext.InvokeCommand.GetCommands('Get-UnusedScriptAllowlist', 'Function', $false)).Count) { ,@(Get-UnusedScriptAllowlist 6>$null) }
    } $configPath
    return (ConvertTo-UnusedScriptAllowlist -Raw $raw)
}

function Find-UnusedScriptNamesInLines {
    <# Which of the lower-case file names in -Names occur in -Lines (case-insensitive). Returns a HashSet. #>
    param([AllowEmptyCollection()][string[]]$Names = @(), [AllowEmptyCollection()][string[]]$Lines = @())
    $found = New-Object 'System.Collections.Generic.HashSet[string]'
    if (-not $Names.Count) { return , $found }
    foreach ($l in $Lines) {
        if (-not $l) { continue }
        $low = $l.ToLowerInvariant()
        foreach ($n in $Names) { if ($low.Contains($n)) { [void]$found.Add($n) } }
    }
    return , $found
}

function Get-UnusedScriptShellHistory {
    <#
        The shell history lines of this machine: PSReadLine (Windows PowerShell and pwsh share the path
        pattern), bash and zsh. @{ Lines; Count }. A file that does not read is skipped.
    #>
    param([string]$UserHome = '', [string]$AppData = '')
    $paths = @()
    if ($AppData) {
        $paths += (Join-Path $AppData 'Microsoft\Windows\PowerShell\PSReadLine\ConsoleHost_history.txt')
        $paths += (Join-Path $AppData 'Microsoft\PowerShell\PSReadLine\ConsoleHost_history.txt')
    }
    if ($UserHome) {
        $paths += (Join-Path $UserHome '.local/share/powershell/PSReadLine/ConsoleHost_history.txt')
        $paths += (Join-Path $UserHome '.bash_history')
        $paths += (Join-Path $UserHome '.zsh_history')
    }
    $lines = New-Object System.Collections.Generic.List[string]
    foreach ($p in ($paths | Select-Object -Unique)) {
        $info = Get-Item -LiteralPath $p -ErrorAction SilentlyContinue
        if (-not $info -or $info.PSIsContainer -or $info.Length -gt $script:UnusedScriptMaxEvidenceBytes) { continue }
        try { foreach ($l in [System.IO.File]::ReadAllLines($p)) { $lines.Add($l) } } catch { }
    }
    return @{ Lines = $lines.ToArray(); Count = $lines.Count }
}

function Get-UnusedScriptTranscriptDir {
    <# Claude Code's transcript folder for this checkout: ~/.claude/projects/<root with every non-alphanumeric as '-'>. #>
    param([Parameter(Mandatory)][string]$RepoRoot, [string]$UserHome = '')
    if (-not $UserHome) { return '' }
    $project = $RepoRoot -replace '[^A-Za-z0-9]', '-'
    return (Join-Path $UserHome (Join-Path '.claude\projects' $project))
}

function Get-UnusedScriptTranscriptDirs {
    <#
        This checkout's transcript folder and those of its worktrees: a worktree lives under the root
        (.claude/worktrees/<name>), so its folder name starts with the checkout's own plus a dash. A sibling
        repo whose name merely extends this one's matches too, which errs toward "used".
    #>
    param([Parameter(Mandatory)][string]$RepoRoot, [string]$UserHome = '')
    $own = Get-UnusedScriptTranscriptDir -RepoRoot $RepoRoot -UserHome $UserHome
    if (-not $own) { return @() }
    $parent = Split-Path $own -Parent
    $leaf = Split-Path $own -Leaf
    if (-not (Test-Path -LiteralPath $parent -PathType Container)) { return @() }
    return @(Get-ChildItem -LiteralPath $parent -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq $leaf -or $_.Name.StartsWith($leaf + '-', [System.StringComparison]::OrdinalIgnoreCase) } |
        ForEach-Object { $_.FullName })
}

function Find-UnusedScriptRunsInTranscripts {
    <#
        Which of -Names a tool call in the transcripts under -Dirs ran, in transcripts written in the last
        -Days days. Only a JSON "command" value counts, so a script that was only read, discussed or
        printed is not a run. A transcript over the evidence cap is skipped. @{ Found (HashSet); Files;
        Since (the oldest transcript in the window, or $null) }.
    #>
    param(
        [AllowEmptyCollection()][string[]]$Names = @(),
        [AllowEmptyCollection()][string[]]$Dirs = @(),
        [int]$Days = 90,
        [datetime]$Now = (Get-Date)
    )
    $found = New-Object 'System.Collections.Generic.HashSet[string]'
    $result = @{ Found = $found; Files = 0; Since = $null }
    $Dirs = @($Dirs | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) })
    if (-not $Names.Count -or -not $Dirs.Count) { return $result }
    $cut = $Now.AddDays(-$Days)
    $files = @($Dirs | ForEach-Object { Get-ChildItem -LiteralPath $_ -Filter '*.jsonl' -File -Recurse -ErrorAction SilentlyContinue } |
        Where-Object { $_.LastWriteTime -gt $cut -and $_.Length -le $script:UnusedScriptMaxEvidenceBytes })
    $result.Files = $files.Count
    if (-not $files.Count) { return $result }
    $result.Since = ($files | Sort-Object LastWriteTime | Select-Object -First 1).LastWriteTime
    # Newest first, and stop once every name has a run: a script that is in use costs one or two files,
    # and only a real finding pays for reading them all. A cheap ordinal IndexOf decides whether a
    # file is worth the regex at all. The value of "command" is a JSON string, so the match cannot
    # cross an unescaped quote -- a script that was only read, discussed or printed is not a run.
    $left = New-Object 'System.Collections.Generic.HashSet[string]' (, [string[]]$Names)
    foreach ($f in ($files | Sort-Object LastWriteTime -Descending)) {
        $text = $null
        try { $text = [System.IO.File]::ReadAllText($f.FullName) } catch { continue }
        foreach ($n in @($left)) {
            if ($text.IndexOf($n, [System.StringComparison]::OrdinalIgnoreCase) -lt 0) { continue }
            $pattern = '"command"\s*:\s*"(?:[^"\\]|\\.)*?' + [regex]::Escape($n)
            if ([regex]::IsMatch($text, $pattern, 'IgnoreCase')) { [void]$found.Add($n); [void]$left.Remove($n) }
        }
        if (-not $left.Count) { break }
    }
    return $result
}

function Invoke-UnusedScriptCheck {
    <#
        The whole check against a checkout. @{ Scripts (how many weighed); Unreferenced (count);
        Findings = @(@{ Path; LastCommit }); Transcripts = @{ Files; Since }; History (line count); Days }.
        git is asked read-only; -UserHome / -AppData are where the run evidence is read ('' skips it).
    #>
    param(
        [Parameter(Mandatory)][string]$RepoRoot,
        [AllowEmptyCollection()][object[]]$Allow = @(),
        [int]$Days = 90,
        [string]$UserHome = '',
        [string]$AppData = '',
        [int]$Shown = 8
    )
    $files = @(git -C $RepoRoot -c core.quotePath=true ls-files 2>$null | ForEach-Object { ConvertFrom-UnusedScriptGitLine $_ })
    $scripts = @(Get-UnusedScriptCandidates -Files $files | Where-Object { -not (Test-UnusedScriptAllowed -Script $_ -Allow $Allow) })
    $base = @{ Scripts = $scripts.Count; Unreferenced = 0; Findings = @(); Transcripts = @{ Files = 0; Since = $null }; History = 0; Days = $Days }
    if (-not $scripts.Count) { return $base }

    $sources = Get-UnusedScriptReferenceSources -Files $files
    # A closure does not see $script: variables (GetNewClosure gives it a module scope of its own), so the
    # cap is copied into a local first. Left as $script:, it reads $null, every source counts as too large,
    # and every script reads as unreferenced -- measured on the first run of this check.
    $maxBytes = $script:UnusedScriptMaxSourceBytes
    $reader = {
        param($rel)
        $full = Join-Path $RepoRoot $rel
        $info = Get-Item -LiteralPath $full -ErrorAction SilentlyContinue
        if (-not $info -or $info.PSIsContainer -or $info.Length -gt $maxBytes) { return $null }
        [System.IO.File]::ReadAllText($full)
    }.GetNewClosure()
    $refs = Get-UnusedScriptReferences -Sources $sources -ReadText $reader
    $unref = @($scripts | Where-Object { -not (Test-UnusedScriptReferenced -Script $_ -References $refs) })
    $base.Unreferenced = $unref.Count
    if (-not $unref.Count) { return $base }

    $names = @($unref | ForEach-Object { ([System.IO.Path]::GetFileName($_)).ToLowerInvariant() } | Select-Object -Unique)
    $history = Get-UnusedScriptShellHistory -UserHome $UserHome -AppData $AppData
    $base.History = $history.Count
    $inHistory = Find-UnusedScriptNamesInLines -Names $names -Lines $history.Lines
    $left = @($names | Where-Object { -not $inHistory.Contains($_) })
    $runs = Find-UnusedScriptRunsInTranscripts -Names $left -Dirs (Get-UnusedScriptTranscriptDirs -RepoRoot $RepoRoot -UserHome $UserHome) -Days $Days
    $base.Transcripts = @{ Files = $runs.Files; Since = $runs.Since }

    $findings = @()
    foreach ($s in $unref) {
        $n = ([System.IO.Path]::GetFileName($s)).ToLowerInvariant()
        if ($inHistory.Contains($n) -or $runs.Found.Contains($n)) { continue }
        # One git process per line the hook prints (at most -Shown), not per finding.
        $last = if ($findings.Count -lt $Shown) { [string](git -C $RepoRoot log -1 --format=%cs -- $s 2>$null | Select-Object -First 1) } else { '' }
        $findings += @{ Path = $s; LastCommit = $last }
    }
    $base.Findings = $findings
    return $base
}
