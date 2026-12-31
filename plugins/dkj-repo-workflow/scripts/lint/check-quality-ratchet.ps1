<#
.SYNOPSIS
    The quality ratchet (issue #5115): run each counted check the repo declares in Get-QualityRatchets,
    and fail when any file's count rises above its committed baseline.

.DESCRIPTION
    Every decision sits in scripts/lib/quality-ratchet-lib.ps1 (the seam, the count format, the baseline
    file and the comparison, all documented there). This file runs the commands, prints, and sets the exit
    code.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/lint/check-quality-ratchet.ps1

    THREE CALLERS, ONE ANSWER. The lint gate in gate-lib's Invoke-WorkflowGates runs it after the repo's
    own lint script passes (open-pr, -GatesOnly, cut-release), live-preflight runs it in its gates step,
    and a consumer's CI runs it as one step beside its lint script. A repo that answers no
    Get-QualityRatchets gets a one-line [SKIP] and exit 0 from every one of them, unless the trunk still
    holds a baseline no ratchet reads any more (#5131): the gate and live-preflight start this script on an
    empty seam too (#5134), so the last ratchet dropped without a tombstone is judged.

    EXIT CODES: 0 nothing rose (falls are reported and invite a record); 1 a file rose, a check could not
    be measured, a baseline is missing or unreadable, or the seam is malformed.

    RECORDING. A bare run writes nothing. -Record writes each baseline LOWER-ONLY: a file that fell takes
    its new count, a file that rose keeps its old ceiling and keeps failing. A missing baseline is created
    by -Record from the current counts, which is how a check is adopted: today's debt becomes the ceiling.
    -Raise -Reason '<why>' is the one deliberate loosening: the current counts are written as they are,
    the reason is written into the baseline as "raised", and it is printed so it can go in the PR body.
    Neither flag is passed by any automated caller: a gate that rewrote its own memory would be the one
    thing able to raise it without anybody saying so.

    THE BASELINE IS HELD AGAINST THE TRUNK TOO (issue #5125). A bare run also reads each baseline as it
    stands at the branch's merge-base with the trunk (Resolve-TrunkMergeBase, Get-GitFileTextAtRef) and
    fails where a ceiling rose without a new "raised" reason -- the hand edit that otherwise passed every
    gate. Where there is no trunk to compare with (no git, no trunk ref, no merge-base) it says so in one
    [NOTE] line and judges the counts alone -- except in CI ($env:CI = 'true'), where it fails closed;
    the decision itself is Get-RatchetCeilingVerdict's.

    A MOVED BASELINE IS HELD AGAINST WHERE IT CAME FROM (issue #5129). Where the trunk has no file at a
    ratchet's Baseline path, the trunk's baselines are found by content and the one carrying the same
    check name is the comparison; an unexplained new baseline beside an orphaned one needs a reason. The
    rules are in quality-ratchet-lib.ps1, under "A MOVED BASELINE IS NOT AN ADOPTION".

    A DROPPED RATCHET NEEDS A REASON (issue #5131). A bare run also holds every trunk baseline that no
    declared ratchet carries by check name (an orphan) to a tombstone: the baseline file rewritten with
    "dropped": "<reason>", which -Drop -Reason '<why>' writes (and prints the reason for the PR body). An
    orphan with no tombstone fails, and so does removing the LAST ratchet: where none is declared the script
    still reads the trunk's baselines and judges those, and prints [SKIP] only when there is no orphan or no
    trunk to compare with (CI included: there is no comparison to make). This costs one git grep per bare run
    that has a trunk. -Check judges nothing about dropped ratchets. The rules are in quality-ratchet-lib.ps1,
    under "A DROPPED RATCHET NEEDS A REASON".

.PARAMETER Check
    Run only the ratchet with this Name. Default: all of them. A run with -Check does not judge dropped ratchets.

.PARAMETER Record
    Write the baselines, lower-only (see above). A missing baseline is created.

.PARAMETER Raise
    With -Record implied: write the current counts as the baselines, rises included. Needs -Reason.

.PARAMETER Reason
    Why the ceiling goes up. Required with -Raise.

.PARAMETER Drop
    Write a tombstone for every ratchet that was dropped from Get-QualityRatchets: the trunk's baseline for
    it, rewritten with "dropped": "<reason>". Needs -Reason and a trunk; cannot be combined with -Raise or
    -Record. Works where no ratchet is declared any more.

.PARAMETER RootOverride
    A fixture root, so the suite can judge a tree other than the checkout.

.EXAMPLE
    powershell -NoProfile -ExecutionPolicy Bypass -File scripts/lint/check-quality-ratchet.ps1 -Record
#>
[CmdletBinding()]
param(
    [string]$Check = '',
    [switch]$Record,
    [switch]$Raise,
    [switch]$Drop,
    [string]$Reason = '',
    [string]$RootOverride = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# NO SOURCE-REPO GUARD, for the reason check-always-on-budget gives: the gate and live-preflight run
# this from the plugin mirror against the current repo, the source repo included.

. (Join-Path $PSScriptRoot '..\lib\command-probe-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\check-report-lib.ps1')
. (Join-Path $PSScriptRoot '..\lib\native-capture-lib.ps1')
$checkLib = Join-Path $PSScriptRoot '..\lib\consumer-check-lib.ps1'
if (Test-Path -LiteralPath $checkLib -PathType Leaf) { . $checkLib }

$repoRoot = ''
if (Test-FunctionDefined 'Resolve-CheckRepoRoot') {
    $repoRoot = Resolve-CheckRepoRoot -RootOverride $RootOverride
} elseif ($RootOverride) {
    $repoRoot = $RootOverride
} elseif ($env:CLAUDE_PROJECT_DIR) {
    $repoRoot = $env:CLAUDE_PROJECT_DIR
}
if (-not $repoRoot) {
    Write-Host '[SKIP]  no repo root could be resolved -- no quality ratchet was run.'
    exit 0
}
$repoRoot = [System.IO.Path]::GetFullPath($repoRoot)

# repo-config.ps1 is where the seam lives. A repo whose config does not load has ratchets nobody can read,
# which is an error rather than a skip: a skip there would read as "this repo declared none".
$repoConfig = Join-Path $repoRoot 'scripts\repo-config.ps1'
if (Test-Path -LiteralPath $repoConfig -PathType Leaf) {
    try { . $repoConfig } catch {
        Write-Host "[ERROR] scripts/repo-config.ps1 failed to load ($(Format-SafeProseToken -Value $_.Exception.Message)) -- the quality ratchets could not be read." -ForegroundColor Red
        exit 1
    }
}

. (Join-Path $PSScriptRoot '..\lib\quality-ratchet-lib.ps1')
# The trunk comparison (#5125). Guarded like consumer-check-lib: a half-updated plugin cache without the
# lib loses that one comparison, never the whole ratchet.
$trunkBaseLib = Join-Path $PSScriptRoot '..\lib\trunk-base-lib.ps1'
if (Test-Path -LiteralPath $trunkBaseLib -PathType Leaf) { . $trunkBaseLib }

if ($Drop -and ($Raise -or $Record)) {
    Write-Host '[ERROR] -Drop cannot be combined with -Raise or -Record: it writes tombstones for dropped ratchets and nothing else. Nothing was written.' -ForegroundColor Red
    exit 1
}
if (($Raise -or $Drop) -and -not $Reason.Trim()) {
    $what = if ($Drop) { '-Drop' } else { '-Raise' }
    $why = if ($Drop) { 'a dropped ratchet is a check the gate stops holding' } else { 'a raise is the one move that loosens the ratchet' }
    Write-Host "[ERROR] $what needs -Reason: $why, so it has to" -ForegroundColor Red
    Write-Host '        leave a sentence behind that a reviewer can argue with. Nothing was written.' -ForegroundColor Red
    exit 1
}
if ($Raise) { $Record = $true }

$read = Get-QualityRatchetSpecs
foreach ($e in $read.Errors) {
    Write-Host "[ERROR] Get-QualityRatchets: $(Format-SafeProseToken -Value $e)" -ForegroundColor Red
}
# Every ratchet the branch declares, -Check or not: a ratchet left out of this run still reads its file.
$declaredSpecs = @($read.Specs)
$specs = $declaredSpecs
if ($Check) { $specs = @($specs | Where-Object { $_.Name -eq $Check }) }
if (@($read.Errors).Count -gt 0) { exit 1 }

$failed = $false
# WHERE THE BRANCH LEFT THE TRUNK, resolved once for every ratchet (#5125). Only a bare run compares: a
# record writes the baseline, and the gate run that follows it judges what was written. Resolved before the
# "no ratchet declared" exit, because a dropped ratchet (#5131) is judged against the trunk even when it was
# the last one; the notes about a missing trunk come after that exit.
$trunkMergeBase = ''
$trunkWhy = 'trunk-base-lib.ps1 is not loaded'
if (-not $Record) {
    if (Test-FunctionDefined 'Resolve-TrunkMergeBase') {
        $resolvedTrunk = Resolve-TrunkMergeBase -RepoRoot $repoRoot
        $trunkMergeBase = $resolvedTrunk.MergeBase
        $trunkWhy = $resolvedTrunk.Reason
    }
}
# THE TRUNK'S BASELINES, FOUND BY CONTENT (#5129, #5131): read at most once per run -- one git grep -- when a
# ratchet has no trunk file at its own Baseline path (a moved path is compared with where it came from) and
# in every bare run that has a trunk, to find the orphans a dropped ratchet leaves (#5131). git grep narrows
# to the files naming all three keys a baseline has; each candidate must then parse as one. A grep that could
# not be measured fails: "no trunk baselines" would read every moved or dropped baseline as nothing at all.
$trunkFiles = @()
$trunkScanError = ''
$trunkScanned = $false
function Read-TrunkRatchetFiles {
    $script:trunkScanned = $true
    $grep = Invoke-NativeReadCapture -Utf8 -DiscardStderr -FilePath 'git' -Arguments @('-C', $repoRoot, '-c', 'core.quotePath=false', 'grep', '-l', '--all-match', '-F', '-e', '"schema"', '-e', '"check"', '-e', '"files"', $trunkMergeBase, '--')
    if (-not ((Test-NativeExitMeasured -Capture $grep) -and -not $grep.TimedOut -and -not $grep.ShortRead -and (@(0, 1) -contains [int]$grep.ExitCode))) {
        $script:trunkScanError = "git grep: $(Get-NativeExitLabel -Capture $grep)"
        return
    }
    $prefix = "${trunkMergeBase}:"
    foreach ($line in @($grep.Output)) {
        $hit = "$line".Trim()
        if (-not $hit.StartsWith($prefix)) { continue }
        $hitPath = $hit.Substring($prefix.Length)
        try { $hitText = Get-GitFileTextAtRef -Ref $trunkMergeBase -Path $hitPath -RepoRoot $repoRoot } catch { $script:trunkScanError = $_.Exception.Message; return }
        if ($null -eq $hitText) { continue }
        $hitBase = ConvertFrom-RatchetBaselineText -Text $hitText
        if (-not $hitBase.Unreadable -and $hitBase.Check) { $script:trunkFiles += [pscustomobject]@{ Path = $hitPath; Baseline = $hitBase } }
    }
}
function Resolve-RatchetRepoPath {
    # The full path of a repo-relative path read from the trunk's tree, or '' where it would leave the repo.
    param([string]$RelativePath)
    $prefixFull = [System.IO.Path]::GetFullPath($repoRoot).TrimEnd('\') + '\'
    $full = [System.IO.Path]::GetFullPath((Join-Path $repoRoot ($RelativePath -replace '/', '\')))
    if (-not $full.StartsWith($prefixFull, [System.StringComparison]::OrdinalIgnoreCase)) { return '' }
    return $full
}
function Invoke-DroppedJudgement {
    # A DROPPED RATCHET NEEDS A REASON (#5131): hold every orphaned trunk baseline to
    # Get-RatchetDroppedVerdict. Returns @{ Failed; Judged }, Judged being the orphans that were not
    # already retired tombstones.
    $result = [pscustomobject]@{ Failed = $false; Judged = 0 }
    if (-not $script:trunkScanned) { Read-TrunkRatchetFiles }
    if ($script:trunkScanError) {
        Write-Host "[ERROR] the trunk's baselines could not be read ($(Format-SafeProseToken -Value $script:trunkScanError)), so a dropped ratchet cannot be ruled out." -ForegroundColor Red
        $result.Failed = $true
        return $result
    }
    foreach ($o in @(Get-RatchetOrphans -TrunkFiles $script:trunkFiles -Declared $script:declaredSpecs)) {
        $full = Resolve-RatchetRepoPath -RelativePath $o.Path
        $workingText = $null
        if ($full -and (Test-Path -LiteralPath $full -PathType Leaf)) { $workingText = [System.IO.File]::ReadAllText($full) }
        $v = Get-RatchetDroppedVerdict -Orphan $o -WorkingText $workingText
        if ($v.Kind -eq 'retired') { continue }
        $result.Judged++
        $where = "$(Format-SafePathToken -Value $o.Path) (check '$(Format-SafeToken -Value $o.Baseline.Check)')"
        if ($v.Kind -eq 'dropped') {
            Write-Host "[OK]    quality ratchet dropped: $where is a tombstone on this branch, with the reason: $(Format-SafeProseToken -Value $v.Reason)" -ForegroundColor Yellow
        } else {
            Write-Host "[ERROR] quality ratchet dropped without a reason: the trunk holds a baseline at $where that no ratchet in Get-QualityRatchets reads any more." -ForegroundColor Red
            Write-Host "        Dropping a ratchet stops the gate holding that check, so it has to leave a reason in the diff: run this script with" -ForegroundColor Red
            Write-Host "        -Drop -Reason '<why>' and commit the tombstone it writes, or restore the entry in Get-QualityRatchets." -ForegroundColor Red
            $result.Failed = $true
        }
    }
    return $result
}

if ($Drop) {
    if (-not $trunkMergeBase) {
        Write-Host "[ERROR] -Drop needs a trunk to find the dropped baselines in ($(Format-SafeProseToken -Value $trunkWhy)). Nothing was written." -ForegroundColor Red
        exit 1
    }
    Read-TrunkRatchetFiles
    if ($trunkScanError) {
        Write-Host "[ERROR] -Drop could not read the trunk's baselines ($(Format-SafeProseToken -Value $trunkScanError)). Nothing was written." -ForegroundColor Red
        exit 1
    }
    $todo = @(Get-RatchetOrphans -TrunkFiles $trunkFiles -Declared $declaredSpecs | Where-Object { -not [string]$_.Baseline.Dropped })
    if ($todo.Count -eq 0) {
        Write-Host '[OK]    no trunk baseline is orphaned by Get-QualityRatchets -- there is nothing to drop; nothing written.' -ForegroundColor Green
        exit 0
    }
    foreach ($o in $todo) {
        $full = Resolve-RatchetRepoPath -RelativePath $o.Path
        if (-not $full) {
            Write-Host "[ERROR] the trunk baseline $(Format-SafePathToken -Value $o.Path) does not resolve to a plain file inside the repo; not written." -ForegroundColor Red
            $failed = $true
            continue
        }
        # A tombstone this branch already wrote for the same check keeps its own reason.
        if (Test-Path -LiteralPath $full -PathType Leaf) {
            if ((Get-RatchetDroppedVerdict -Orphan $o -WorkingText ([System.IO.File]::ReadAllText($full))).Kind -eq 'dropped') {
                Write-Host "[OK]    $(Format-SafePathToken -Value $o.Path) is already a tombstone for '$(Format-SafeToken -Value $o.Baseline.Check)' -- left as it is." -ForegroundColor Green
                continue
            }
        }
        $text = Format-RatchetBaseline -Name $o.Baseline.Check -Counts $o.Baseline.Counts -Dropped $Reason
        $dir = Split-Path -Parent $full
        if (-not (Test-Path -LiteralPath $dir -PathType Container)) { [void](New-Item -ItemType Directory -Path $dir -Force) }
        [System.IO.File]::WriteAllText($full, $text, (New-Object System.Text.UTF8Encoding $false))
        Write-Host "[OK]    tombstone written at $(Format-SafePathToken -Value $o.Path) for the dropped check '$(Format-SafeToken -Value $o.Baseline.Check)'. Commit it." -ForegroundColor Yellow
    }
    Write-Host "        Reason, for the PR body: $(Format-SafeProseToken -Value $Reason)" -ForegroundColor Yellow
    if ($failed) { exit 1 }
    exit 0
}

if ($specs.Count -eq 0) {
    if ($Check) {
        Write-Host "[ERROR] no quality ratchet is named '$(Format-SafeToken -Value $Check)' in Get-QualityRatchets." -ForegroundColor Red
        exit 1
    }
    # NO RATCHET DECLARED, but the last one may just have been dropped (#5131): with a trunk, judge its
    # orphans. Without a trunk there is no comparison to make, so it stays a [SKIP], in CI too.
    if ($trunkMergeBase) {
        $dj = Invoke-DroppedJudgement
        if ($dj.Failed) { exit 1 }
        if ($dj.Judged -gt 0) { exit 0 }
    }
    Write-Host '[SKIP]  this repo declares no quality ratchet (Get-QualityRatchets in scripts/repo-config.ps1) -- nothing to hold.'
    exit 0
}

if (-not $Record -and -not $trunkMergeBase) {
    # IN CI A MISSING TRUNK FAILS CLOSED (security review, #5125): a shallow PR checkout has no
    # origin/<trunk>, and a [NOTE] there would skip the one check that run exists to make. Locally it
    # stays a note, because a checkout with no trunk is a fixture or a fresh clone, not a PR.
    if ("$env:CI" -eq 'true') {
        Write-Host "[ERROR] no trunk to hold the baselines against ($(Format-SafeProseToken -Value $trunkWhy)), and this is a CI run -- give this step a checkout with the trunk fetched (actions/checkout with fetch-depth: 0)." -ForegroundColor Red
        exit 1
    }
    Write-Host "[NOTE]  no trunk to hold the baselines against ($(Format-SafeProseToken -Value $trunkWhy)) -- a ceiling raised by hand or a ratchet dropped is not detected in this run; the counts are still judged." -ForegroundColor Yellow
}
# Set when a declared ratchet's new baseline was accepted as a moved-and-renamed one (#5129): that ratchet
# accounts for the orphans, so the dropped judgement (#5131) leaves them alone.
$orphansAccounted = $false
# THE ROOT REACHES THE CHILD THROUGH THE ENVIRONMENT, never interpolated into the command text: PowerShell
# also ends a single-quoted literal on U+2018..U+201B, so doubling "'" alone let a checkout folder with a
# typographic apostrophe end the literal early and run the rest of its name (security review, #5115).
$env:DKJ_QUALITY_RATCHET_ROOT = $repoRoot
$rootPrefix = [System.IO.Path]::GetFullPath($repoRoot).TrimEnd('\') + '\'
foreach ($spec in $specs) {
    $label = "quality ratchet '$($spec.Name)'"
    $baselinePath = [System.IO.Path]::GetFullPath((Join-Path $repoRoot ($spec.Baseline -replace '/', '\')))
    if (-not $baselinePath.StartsWith($rootPrefix, [System.StringComparison]::OrdinalIgnoreCase) -or $baselinePath.Substring($rootPrefix.Length).Contains(':')) {
        Write-Host "[ERROR] ${label}: the Baseline path does not resolve to a plain file inside the repo." -ForegroundColor Red
        $failed = $true
        continue
    }

    # The command runs in a child powershell from the repo root, so its own noise cannot trip this
    # script's error preference and a relative path in it means what its author meant.
    $cmd = "Set-Location -LiteralPath `$env:DKJ_QUALITY_RATCHET_ROOT`n" + $spec.Command
    # Asked again when its exit code was lost (#5505): the command counts and writes nothing.
    $run = Invoke-NativeReadCapture -FilePath 'powershell' -Arguments @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-Command', $cmd) -DiscardStderr -TimeoutSeconds 1800
    $parsed = ConvertFrom-RatchetOutput -Lines @($run.Output)
    # MEASURED MEANS AN EXIT THE SPEC NAMES (default 0), counts or no counts: a counter that died halfway
    # prints SOME counts, and reading those as the whole would turn every file it never reached into a fall.
    $measured = (-not $run.TimedOut) -and (-not $run.ShortRead) -and (Test-NativeExitMeasured -Capture $run) -and (@($spec.ExitCodes) -contains [int]$run.ExitCode)
    if (-not $measured) {
        Write-Host "[ERROR] ${label}: the command did not complete a measurement ($(Get-NativeExitLabel -Capture $run); measured exits: $(@($spec.ExitCodes) -join ', ')). An unmeasured file is not a clean one, so this fails rather than reading as zero or as a fall." -ForegroundColor Red
        $failed = $true
        continue
    }
    if (@($parsed.Bad).Count -gt 0) {
        Write-Host "[ERROR] ${label}: $(@($parsed.Bad).Count) output line(s) are not '<path><TAB><count>', e.g.: $(Format-SafeProseToken -Value $parsed.Bad[0])" -ForegroundColor Red
        Write-Host '        A ratchet that skips what it cannot read lets that part grow, so the command must print counts and nothing else on stdout.' -ForegroundColor Red
        $failed = $true
        continue
    }
    $current = $parsed.Counts
    $total = 0; foreach ($v in $current.Values) { $total += [int]$v }

    $baseline = Read-RatchetBaseline -Path $baselinePath -Check $spec.Name
    if ($baseline -and $baseline.Unreadable) {
        Write-Host "[ERROR] ${label}: the baseline at $($spec.Baseline) cannot be read: $($baseline.Unreadable). It is not overwritten -- it is the only record of where the repo has been." -ForegroundColor Red
        $failed = $true
        continue
    }
    if ($baseline -and $baseline.Dropped -and -not $Record) {
        Write-Host "[ERROR] ${label}: the baseline at $($spec.Baseline) is a tombstone (dropped: $(Format-SafeProseToken -Value $baseline.Dropped)), and a declared ratchet cannot be one. Record it again with -Record to restore it, or remove the entry from Get-QualityRatchets." -ForegroundColor Red
        $failed = $true
        continue
    }
    if (-not $baseline) {
        if ($Record) {
            $baselineDir = Split-Path -Parent $baselinePath
            if (-not (Test-Path -LiteralPath $baselineDir -PathType Container)) { [void](New-Item -ItemType Directory -Path $baselineDir -Force) }
            [System.IO.File]::WriteAllText($baselinePath, (Format-RatchetBaseline -Name $spec.Name -Counts $current), (New-Object System.Text.UTF8Encoding $false))
            Write-Host "[OK]    ${label}: baseline created at $($spec.Baseline) -- $total finding(s) in $($current.Count) file(s) is the ceiling from here on. Commit it." -ForegroundColor Green
        } else {
            Write-Host "[ERROR] ${label}: no baseline at $($spec.Baseline). Adopt the ratchet by recording today's counts as the ceiling:" -ForegroundColor Red
            Write-Host "        powershell -NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Check $($spec.Name) -Record   -- then commit the file." -ForegroundColor Red
            $failed = $true
        }
        continue
    }

    if ($trunkMergeBase) {
        $trunkBaseline = $null
        $trunkRead = ''
        $trunkText = $null
        try {
            $trunkText = Get-GitFileTextAtRef -Ref $trunkMergeBase -Path $spec.Baseline -RepoRoot $repoRoot
            # NO -Check HERE (security review, #5125): the branch's name for the check is not what is judged,
            # and a PR that renamed the check would otherwise turn the trunk's baseline unreadable and skip this.
            if ($null -ne $trunkText) { $trunkBaseline = ConvertFrom-RatchetBaselineText -Text $trunkText }
        } catch {
            $trunkRead = $_.Exception.Message
        }
        if (-not $trunkRead -and $null -eq $trunkText -and -not $trunkScanned) { Read-TrunkRatchetFiles }
        if ($trunkRead) {
            Write-Host "[ERROR] ${label}: the trunk's baseline could not be read ($(Format-SafeProseToken -Value $trunkRead)), so a raised ceiling cannot be ruled out." -ForegroundColor Red
            $failed = $true
        } elseif ($trunkBaseline -and $trunkBaseline.Unreadable) {
            Write-Host "[NOTE]  ${label}: the trunk's baseline cannot be read ($($trunkBaseline.Unreadable)) -- this branch's ceilings are not compared with it." -ForegroundColor Yellow
        } elseif ($null -eq $trunkText -and $trunkScanError) {
            Write-Host "[ERROR] ${label}: the trunk has no baseline at $($spec.Baseline), and its other baselines could not be read ($(Format-SafeProseToken -Value $trunkScanError)), so a moved baseline cannot be ruled out." -ForegroundColor Red
            $failed = $true
        } else {
            $counterpart = $null
            if ($null -ne $trunkText) {
                $verdict = Get-RatchetCeilingVerdict -Trunk $trunkBaseline -Working $baseline
            } else {
                # NO FILE AT THIS PATH ON THE TRUNK (#5129): moved, renamed-and-moved, or adopted.
                $counterpart = Find-RatchetTrunkCounterpart -Name $spec.Name -TrunkFiles $trunkFiles -Declared $declaredSpecs
                if ($counterpart.Kind -eq 'moved') {
                    $from = (@($counterpart.Sources) | ForEach-Object { Format-SafePathToken -Value $_.Path }) -join ', '
                    Write-Host "        ${label}: the baseline moved from $from on the trunk -- its ceilings are held against that file." -ForegroundColor Cyan
                    $verdict = Get-RatchetMovedVerdict -Working $baseline -Sources @($counterpart.Sources)
                } elseif ($counterpart.Kind -eq 'unclaimed') {
                    $verdict = Get-RatchetUnclaimedVerdict -Working $baseline -Orphans @($counterpart.Orphans)
                } else {
                    $verdict = Get-RatchetCeilingVerdict -Trunk $null -Working $baseline
                }
            }
            if ($verdict.Kind -eq 'unclaimed') {
                Write-Host "[ERROR] ${label}: $(Format-SafePathToken -Value $spec.Baseline) is new against the trunk, while the trunk holds baseline(s) no ratchet here reads any more:" -ForegroundColor Red
                foreach ($o in (@($counterpart.Orphans) | Select-Object -First 10)) {
                    Write-Host ("          {0}  (check '{1}')" -f (Format-SafePathToken -Value $o.Path), (Format-SafeToken -Value $o.Baseline.Check)) -ForegroundColor Red
                }
                Write-Host "        A ratchet moved and renamed cannot be told from a new one, so this needs a reason: record it with" -ForegroundColor Red
                Write-Host "        -Raise -Reason '<why>' (it must differ from the reasons in the baselines listed above), or keep the trunk's name or path." -ForegroundColor Red
                $failed = $true
            } elseif ($verdict.Kind -eq 'raised') {
                if ($counterpart -and $counterpart.Kind -eq 'unclaimed') { $orphansAccounted = $true }
                $what = if (@($verdict.Rises).Count -gt 0) { "$(@($verdict.Rises).Count) ceiling(s) raised against the trunk" } else { 'a new baseline beside a trunk baseline no ratchet carries any more' }
                Write-Host "[OK]    ${label}: $what, with the reason: $(Format-SafeProseToken -Value $verdict.Reason)" -ForegroundColor Yellow
            } elseif ($verdict.Kind -eq 'unrecorded') {
                Write-Host "[ERROR] ${label}: $(@($verdict.Rises).Count) ceiling(s) in $($spec.Baseline) are higher than on the trunk, and the baseline carries no new reason:" -ForegroundColor Red
                foreach ($r in (@($verdict.Rises) | Select-Object -First 20)) {
                    Write-Host ("          {0}  {1} -> {2}" -f (Format-SafePathToken -Value $r.Path), $r.Baseline, $r.Current) -ForegroundColor Red
                }
                if (@($verdict.Rises).Count -gt 20) { Write-Host "          ... and $(@($verdict.Rises).Count - 20) more" -ForegroundColor Red }
                Write-Host "        A baseline raised by hand loosens the ratchet with nothing to say why. Restore it, or raise it" -ForegroundColor Red
                Write-Host "        with -Raise -Reason '<why>', which writes the reason into the baseline (it must differ from the trunk's)." -ForegroundColor Red
                $failed = $true
            }
        }
    }

    $rows  = @(Compare-RatchetCounts -Baseline $baseline.Counts -Current $current)
    $rises = @($rows | Where-Object { $_.Kind -eq 'rise' })
    $falls = @($rows | Where-Object { $_.Kind -eq 'fall' })
    $baseTotal = 0; foreach ($v in $baseline.Counts.Values) { $baseTotal += [int]$v }

    if ($Record) {
        $out = Get-RatchetRecordCounts -Baseline $baseline.Counts -Current $current -Raise:$Raise
        # -Raise writes its reason; a lower-only record keeps the one already there, so lowering a file on
        # the branch that raised another does not orphan that raise (#5125).
        $raisedText = if ($Raise) { $Reason.Trim() } else { $baseline.Raised }
        if ($Raise -and $baseline.Raised -and $raisedText -ceq $baseline.Raised) {
            Write-Host "        ${label}: this reason is the one the baseline already carries; if the trunk carries it too, the gate refuses the raise. Word it for this raise." -ForegroundColor Yellow
        }
        $text = Format-RatchetBaseline -Name $spec.Name -Counts $out -Raised $raisedText
        $old = [System.IO.File]::ReadAllText($baselinePath) -replace "`r`n", "`n"
        if ($old -ne $text) {
            [System.IO.File]::WriteAllText($baselinePath, $text, (New-Object System.Text.UTF8Encoding $false))
            if ($Raise) {
                Write-Host "[OK]    ${label}: baseline RAISED to the current counts ($baseTotal -> $total). Reason, for the PR body: $(Format-SafeProseToken -Value $Reason)" -ForegroundColor Yellow
            } else {
                $what = if ($falls.Count -gt 0) { "lowered for $($falls.Count) file(s)" } else { 'rewritten in its canonical form (no count changed)' }
                Write-Host "[OK]    ${label}: baseline $what. Commit $($spec.Baseline)." -ForegroundColor Green
            }
        } else {
            Write-Host "[OK]    ${label}: baseline already current -- nothing written." -ForegroundColor Green
        }
        if (-not $Raise -and $rises.Count -gt 0) {
            Write-Host "        $($rises.Count) file(s) rose and kept their old ceiling; a lower-only record never raises one." -ForegroundColor Yellow
            $failed = $true
        }
        if ($Raise) { continue }
    }

    if ($rises.Count -gt 0) {
        Write-Host "[ERROR] ${label}: $($rises.Count) file(s) rose above the baseline in $($spec.Baseline) -- new debt is refused at the PR that writes it:" -ForegroundColor Red
        foreach ($r in ($rises | Select-Object -First 20)) {
            Write-Host ("          {0}  {1} -> {2}" -f (Format-SafePathToken -Value $r.Path), $r.Baseline, $r.Current) -ForegroundColor Red
        }
        if ($rises.Count -gt 20) { Write-Host "          ... and $($rises.Count - 20) more" -ForegroundColor Red }
        Write-Host "        Fix the findings, or -- only where the rise is deliberate -- record it with -Raise -Reason '<why>'." -ForegroundColor Red
        $failed = $true
    } elseif (-not $Record) {
        Write-Host "[OK]    ${label}: nothing rose -- $total finding(s) against a ceiling of $baseTotal." -ForegroundColor Green
    }
    if (-not $Record -and $falls.Count -gt 0) {
        Write-Host "        $($falls.Count) file(s) fell below the baseline. Lock that in: run this script with -Record and commit $($spec.Baseline)." -ForegroundColor Cyan
    }
}

# A DROPPED RATCHET NEEDS A REASON (#5131): only a whole bare run judges it, with a trunk to read.
if (-not $Record -and -not $Check -and $trunkMergeBase -and -not $orphansAccounted) {
    if ((Invoke-DroppedJudgement).Failed) { $failed = $true }
}

if ($failed) { exit 1 }
exit 0
