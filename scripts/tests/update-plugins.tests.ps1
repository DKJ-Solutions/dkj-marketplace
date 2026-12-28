<#
.SYNOPSIS
    Tests for scripts/task/update-plugins.ps1 -- #1890's "1 + N commands, run as one" wrapper.

.DESCRIPTION
    The script never talks to the real `claude` CLI or the real plugin-versions.ps1 receipt: a `claude`
    shim on PATH (a .cmd, for the reason park-cycle.tests.ps1's own gh.cmd shim states -- only an
    executable extension on PATHEXT is found by Invoke-NativeCapture's native resolution) ECHOES its
    own argument line, prefixed 'CLAUDE-SHIM-CALLED', so a scenario can tell "the CLI ran with these
    args" apart from "the -DryRun line merely PRINTED the same words" -- the echoed line only exists
    when the shim itself executed. A fixture receipt .ps1 stands in for plugin-versions.ps1 via
    -ReceiptScriptOverride and prints 'FIXTURE-RECEIPT root=... home=...' so a scenario can assert both
    that step 3 ran at all and that it received the same -RootOverride/-UserHomeOverride the caller
    passed to update-plugins.ps1 itself.

    Everything the script prints (the shim's echo included, since it is re-printed by the script's own
    Write-Host per output line, and the receipt's own stdout, since Start-Process -NoNewWindow with no
    redirection of its own inherits the SAME redirected-to-file handle the outer capture already set up)
    lands in one Invoke-NativeCapture -Utf8 result, so every scenario asserts on that one captured text
    exactly like plugin-versions.tests.ps1 already does.

    Scenarios:
      1  two plugins, one marketplace, no failures      -> one marketplace-update call, two
                                                             plugin-update calls (--scope project each),
                                                             the receipt ran with the SAME
                                                             -RootOverride/-UserHomeOverride, exit 0,
                                                             "0 failed"
      2  -DryRun                                        -> every command PRINTED, the shim never ran
                                                             (no CLAUDE-SHIM-CALLED line) and neither did
                                                             the receipt (no FIXTURE-RECEIPT line), exit 0
      3  no plugins enabled                             -> "Nothing to update", exit 0, shim/receipt
                                                             both silent
      4  one malformed id among two valid enables       -> a Skipped line names it, the two valid ids
                                                             still update normally, exit 0
      5  every enabled id is malformed                  -> "Nothing left to update", exit 1, shim/receipt
                                                             both silent (no marketplace call either --
                                                             there is no valid target to derive one from)
      6  the marketplace refresh fails                  -> a FAILED line under step 1, the plugin update
                                                             calls run ANYWAY (continues past a failure),
                                                             the receipt still runs, exit 1
      7  one of two plugin updates fails                -> a FAILED line under step 2 naming only that
                                                             plugin, the OTHER plugin's update still ran,
                                                             the receipt still runs, exit 1
      8  two distinct marketplaces                      -> both are refreshed, in ORDINAL sorted order
      9  a machine-wide (path-less) record beside a     -> '--scope user' and '--scope project'
         record for this checkout, in ONE run                respectively: the scope is per plugin,
                                                             read off the install record (#1986)
      10 -DryRun with a 'local' record                  -> the PRINTED command carries that scope too,
                                                             and stays paste-ready -- nothing is
                                                             appended to it
      11 a record stating no scope at all               -> falls back to project exactly as before, AND
                                                             says so, in a block printed ABOVE step 1
                                                             rather than inside step 2's own output
      12 a path-less user record beside a checkout      -> both are updated ('--scope project' and
         record (#2459)                                      '--scope user'); a path-less MANAGED one
                                                             is not; the summary counts the shadow
      13 -DryRun with that shadow                       -> both commands printed, nothing ran
      14 no record for this checkout, another checkout  -> 'install --scope project' for it, never
         holds one (#2560)                                   'update'; the plugin installed here is still
                                                             updated; the summary counts the install
      15 -DryRun with no record here                    -> the install command printed, nothing ran
      16 a plugin already current                       -> counted apart from an updated one (#2728)
      17 -AllCheckouts over five recorded folders       -> the clean checkout on its trunk runs, handed
                                                             its OWN root; a feature branch, a dirty
                                                             .claude/, a missing origin/HEAD and a
                                                             clone merely shaped like the source repo
                                                             are skipped (its script never runs); a
                                                             gone folder is counted, not run
      18 -AllCheckouts -DryRun                          -> the clean checkout's command printed, nothing ran
      19 -AllCheckouts with -RootOverride                -> refused, exit 1, nothing ran
      20 -AllCheckouts where a child run fails          -> named FAILED with its exit code, exit 1
      21 this checkout's own records disagree on scope  -> one update per scope ('project', 'local'),
         (#3049)                                             never 'managed', and the path-less user
                                                             shadow beside them is updated too; the
                                                             disagreement is named before step 1
      22 -DryRun with disagreeing records               -> every scope's command printed, nothing ran
      23 a 'user' record for this checkout beside a     -> one '--scope user' call, not a sibling AND
         path-less user record                               a shadow
      24 a retired id (#3055) beside a current one      -> named with its successor and skipped, never
                                                             handed to the CLI and never FAILED; with
                                                             only the retired id enabled, exit 0
      30-33 a trunk behind a real bare origin (#4681)   -> -DryRun announces the fast-forward; the sweep
                                                             fast-forwards BEFORE the child runs; a
                                                             diverged trunk is skipped with a sync-trunk
                                                             hint; an unreachable origin only warns
      34-40 step 2b, the bwj Asana scripts pin (#4941) -> a pin behind on a clean trunk is moved on
                                                             fix/asana-scripts-pin-X-Y-Z, its document
                                                             filled, shipped with -HandOff; an existing
                                                             branch, a checkout off its trunk and a [LEFT]
                                                             workflow are left alone; a ship that fails
                                                             is a failure; an unjudged pin only warns;
                                                             -SkipScriptsPin and -DryRun run no pin step;
                                                             a foreign origin is never shipped to (41)

    Dependency-free (no Pester), same style as plugin-versions.tests.ps1. Pure ASCII (repo convention
    for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Script   = Join-Path $RepoRoot 'scripts\task\update-plugins.ps1'
$Fixture  = Join-Path ([System.IO.Path]::GetTempPath()) "update-plugins-test-$PID-$([guid]::NewGuid().ToString('n'))"
$Utf8Ascii = New-Object System.Text.ASCIIEncoding
$Utf8      = New-Object System.Text.UTF8Encoding $false

. (Join-Path $RepoRoot 'scripts\lib\native-capture-lib.ps1')

$script:pass = 0
$script:fail = 0

function Assert-Equal {
    param($Expected, $Actual, [string]$Label)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label`n         expected: '$Expected'`n         got:      '$Actual'" -ForegroundColor Red }
}
function Assert-True {
    param([bool]$Condition, [string]$Label)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Label" -ForegroundColor Green }
    else { $script:fail++; Write-Host "  [FAIL] $Label" -ForegroundColor Red }
}
function Write-RunOutputOnce {
    # A failed output assert prints what the run DID print, once per run (#5100): 35b went red on CI
    # with exit 1 and neither expected line, and the log could not show which line came instead.
    param([object]$Run)
    if ($Run.PSObject.Properties['OutputShown']) { return }
    $Run | Add-Member -NotePropertyName OutputShown -NotePropertyValue $true
    Write-Host "         the run's output (exit $($Run.Code)):" -ForegroundColor Red
    foreach ($line in ("$($Run.Text)" -split "`n")) { Write-Host "         | $line" }
}
function Assert-Has {
    param([object]$Run, [string]$Needle, [string]$Label)
    $ok = $Run.Squish.Contains(($Needle -replace '\s', ''))
    Assert-True $ok $Label
    if (-not $ok) { Write-RunOutputOnce $Run }
}
function Assert-Lacks {
    param([object]$Run, [string]$Needle, [string]$Label)
    $ok = -not $Run.Squish.Contains(($Needle -replace '\s', ''))
    Assert-True $ok $Label
    if (-not $ok) { Write-RunOutputOnce $Run }
}
function Assert-Before {
    # $First's first occurrence comes before $Second's -- for the ordinal-sort scenario (8).
    param([object]$Run, [string]$First, [string]$Second, [string]$Label)
    $i1 = $Run.Text.IndexOf($First)
    $i2 = $Run.Text.IndexOf($Second)
    Assert-True (($i1 -ge 0) -and ($i2 -ge 0) -and ($i1 -lt $i2)) $Label
}

# Runs in which a capture came back with no measurable exit code -- see Assert-CleanExit (issue #2114).
$script:unmeasured = 0

function Assert-CleanExit {
    <#
        Assert that a run the script should finish cleanly exited 0 -- UNLESS a capture inside it came
        back with no measurable exit code, which the script is SPECIFIED to answer with exit 1.

        THE TWO STATEMENTS COULD NOT BOTH HOLD, and that is the whole of #2114. update-plugins.ps1
        drives the CLI through Invoke-NativeCapture's -Utf8 arm, and that arm can hand back an ExitCode
        which is literally $null -- the child ran, but the value is not a measurement of it (#1931). The
        script consults that state through Get-NativeExitLabel and DELIBERATELY counts it as a failure:
        #2081's audit argues the point at scripts/task/update-plugins.ps1:207 -- this script answers
        "did every update succeed", and for an updater the conservative answer to "I could not tell" is
        no. That decision stands. What could not stand beside it was a suite asserting exit 0 on eight
        scenarios regardless.

        AND THE ARITHMETIC IS WHY THIS IS NOT A RARE EDGE. #1931 measured the state at 2.8% PER CAPTURE
        under 16 lanes of fresh PowerShell children. A full run of this suite makes on the order of 30
        captures through that arm, so the chance of at least one landing in a run is roughly 50% -- not
        the 1-in-300 that the per-capture figure suggests to a quick reader. Measured on PR #2113: red
        in CI twice out of two, green standalone on the same tree, and NOT contention (the focus
        reproducer passed 4/4 under 30 lanes).

        SO THE RUN IS STILL ASSERTED ON, JUST NOT ON THE NUMBER THE RACE OWNS. Everything else in each
        scenario -- which commands ran, with which ids, at which scopes, in which order -- is unaffected
        by this state and is asserted exactly as before. Those are the assertions that carry the
        scenario's meaning; the exit code was the one field a documented race is allowed to move.

        IT IS NOT A BLANKET "0 OR 1". The marker has to be in the output: a run that exits 1 without one
        is a real failure and still fails here.
    #>
    param(
        [Parameter(Mandatory = $true)][object]$Run,
        [Parameter(Mandatory = $true)][string]$Label
    )

    if ($Run.Code -eq 0) { Assert-Equal 0 $Run.Code $Label; return }

    # The phrase Get-NativeExitLabel emits for the unmeasurable case. Matched on its stable opening
    # rather than the whole sentence, which carries an issue number and a remedy clause.
    if ("$($Run.Text)" -match 'no measurable exit code') {
        $script:unmeasured++
        Write-Host "  [UNMEASURED] $Label -- a capture in this run had no measurable exit code (#1931), which this script is specified to answer with exit 1" -ForegroundColor Yellow
        return
    }

    Assert-Equal 0 $Run.Code $Label
}

function Assert-Summary {
    <#
        Assert the SUMMARY LINE a run is specified to print -- the green wording normally, the red
        wording when a capture in that run had no measurable exit code.

        #2114 gave Assert-CleanExit a third state for that capture and stopped there, on a bound its
        own docstring states: "which commands ran, with which ids, at which scopes, in which order --
        is unaffected by this state". True, and it is why those asserts were left alone. The summary
        line is NOT in that class (#2288). update-plugins.ps1 composes it from $marketplaceFailures
        and $updateFailures, and it counts an unmeasurable capture as a failure -- deliberately, argued
        at scripts/task/update-plugins.ps1:207. So the green line at its line 254 is never printed in
        exactly the runs Assert-CleanExit waves through, and scenario 1's two Assert-Has calls on that
        line were red by construction whenever the yellow line appeared above them. Measured twice in
        two full-gate runs, September 22, 2026, at 5 lanes and at 7.

        THE SUBSTITUTE IS AN ASSERT, NOT A WAIVER, and that is the difference from Assert-CleanExit.
        There the field the race owns is a number with nothing left to check; here the script is
        specified to print a DIFFERENT sentence, so the scenario can still prove it printed something
        coherent -- the red summary, naming failures, which is what an unmeasured capture is counted as.
        A run that printed neither summary still fails.

        IT DOES NOT TOUCH $script:unmeasured. That counter counts SCENARIOS waved through on their exit
        code, and a scenario reaching this helper was already counted there by Assert-CleanExit; adding
        to it would report one run twice. The yellow line below says what happened at this assert.
    #>
    param(
        [Parameter(Mandatory = $true)][object]$Run,
        [Parameter(Mandatory = $true)][string]$Needle,
        [Parameter(Mandatory = $true)][string]$Label
    )

    if ("$($Run.Text)" -match 'no measurable exit code') {
        Write-Host "  [UNMEASURED] $Label -- the capture was not measured, so the RED summary is asserted instead (#2288)" -ForegroundColor Yellow
        Assert-Has $Run 'plugin update(s) failed -- see FAILED lines above' "$Label -- the red summary the unmeasured capture calls for"
        return
    }

    Assert-Has $Run $Needle $Label
}

function New-DrivenRun {
    # A run object in the shape Invoke-UP returns, built from console text alone -- for the driven
    # blocks at the foot of this file, where the state under test is a race that cannot be waited for.
    # Code is 1 because every input driven here is a run that ended badly or is specified to.
    param([Parameter(Mandatory = $true)][AllowEmptyString()][string]$Text)
    return [pscustomobject]@{
        Code   = 1
        Text   = $Text
        Squish = ($Text -replace '\s', '')
    }
}

# --- fixture builders --------------------------------------------------------------------------

function New-Case {
    param([Parameter(Mandatory = $true)][string]$Label)
    $repo = Join-Path $Fixture "$Label\repo"
    $homeDir = Join-Path $Fixture "$Label\home"
    $bin  = Join-Path $Fixture "$Label\bin"
    New-Item -ItemType Directory -Path $repo -Force | Out-Null
    New-Item -ItemType Directory -Path $homeDir -Force | Out-Null
    New-Item -ItemType Directory -Path $bin  -Force | Out-Null
    [pscustomobject]@{
        Repo    = $repo
        Home    = $homeDir
        Bin     = $bin
        Receipt = (Join-Path $Fixture "$Label\receipt.ps1")
    }
}

function Get-OrderRewriteScript {
    # The script that rewrites a checkout's .claude/settings.json with its top-level keys reversed and a
    # final newline (#3979). It reads the file from CLAUDE_PROJECT_DIR unless a path is passed.
    return @'
param([string]$File = '')
$f = if ($File) { $File } else { Join-Path $env:CLAUDE_PROJECT_DIR '.claude\settings.json' }
$j = [System.IO.File]::ReadAllText($f) | ConvertFrom-Json
$names = @($j.PSObject.Properties | ForEach-Object { $_.Name })
[array]::Reverse($names)
$o = [ordered]@{}
foreach ($n in $names) { $o[$n] = $j.$n }
[System.IO.File]::WriteAllText($f, (($o | ConvertTo-Json -Depth 10) + "`n"))
'@
}

function Set-Enabled {
    param([string]$RepoDir, [string[]]$Ids = @())
    New-Item -ItemType Directory -Path (Join-Path $RepoDir '.claude') -Force | Out-Null
    $ep = @{}
    foreach ($i in $Ids) { $ep[$i] = $true }
    [System.IO.File]::WriteAllText((Join-Path $RepoDir '.claude\settings.json'),
        (@{ enabledPlugins = $ep } | ConvertTo-Json -Depth 5), $Utf8)
}

function Set-InstallRecords {
    <#
        Writes the fixture home's ~/.claude/plugins/installed_plugins.json -- the administration
        Get-InstallRecord reads, and therefore the file that decides every step-2 `--scope` (#1986).
        $Records is id -> array of hashtables; a record carrying no 'projectPath' is the PATHLESS
        (machine-wide) shape, and one carrying it is a record for this checkout.

        The path is written as given: Get-InstallRecord resolves both sides with Resolve-Path before
        comparing, so the caller hands over the fixture repo's real path and nothing here has to
        normalise it.
    #>
    param([Parameter(Mandatory = $true)][string]$HomeDir, [Parameter(Mandatory = $true)][hashtable]$Records)
    $dir = Join-Path $HomeDir '.claude\plugins'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $dir 'installed_plugins.json'),
        (@{ plugins = $Records } | ConvertTo-Json -Depth 6), $Utf8)
}

function Set-HereRecords {
    # A project-scope record for THIS checkout per id -- the ordinary installed state. Scenarios 1-8
    # predate #1986 and wrote no administration at all; since #2560 that is the "no record here" state,
    # which is an INSTALL, so they carry a record to keep testing what they were written for.
    param([Parameter(Mandatory = $true)][object]$Case, [Parameter(Mandatory = $true)][string[]]$Ids)
    $recs = @{}
    foreach ($i in $Ids) { $recs[$i] = @( @{ scope = 'project'; projectPath = $Case.Repo } ) }
    Set-InstallRecords -HomeDir $Case.Home -Records $recs
}

function New-ClaudeShim {
    <#
        A claude.cmd on PATH. ECHOES its own arg line prefixed 'CLAUDE-SHIM-CALLED' -- proof the CLI
        actually ran, as distinct from -DryRun merely printing the same words -- and exits 1 only when
        the arg line contains $FailNeedle (empty: never fails). A .cmd rather than a .ps1: Invoke-
        NativeCapture resolves 'claude' as a native command, found on PATHEXT only as an executable
        (same reasoning as park-cycle.tests.ps1's gh.cmd shim).

        $CurrentNeedle (empty: never) makes a matching call print the CLI's no-op sentence, "is already
        at the latest version", and still exit 0 -- the call that moved nothing (#2728).
    #>
    param([Parameter(Mandatory = $true)][string]$BinDir, [string]$FailNeedle = '', [string]$CurrentNeedle = '', [string]$RewriteMode = '', [switch]$RecordCwd)
    $body = "@echo off`r`necho CLAUDE-SHIM-CALLED %*`r`n"
    # -RecordCwd also echoes the working directory the call ran from (#5411).
    if ($RecordCwd) { $body += "echo CLAUDE-SHIM-CWD %CD%`r`n" }
    # $RewriteMode (empty: never) makes every call rewrite the visited checkout's .claude/settings.json,
    # the way the real CLI does (#3792): 'lf' with line endings only (CRLF -> LF), 'content' with a
    # real change. The checkout is read from CLAUDE_PROJECT_DIR, which the sweep sets per child.
    # 'order' (#3979) re-serializes it with its top-level keys reversed and a final newline added -- the
    # same value, written the way the CLI moved `enabledPlugins` to the end.
    if ($RewriteMode -eq 'order') {
        [System.IO.File]::WriteAllText((Join-Path $BinDir 'rewrite.ps1'), (Get-OrderRewriteScript), $Utf8Ascii)
        $body += "powershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0rewrite.ps1`"`r`n"
    } elseif ($RewriteMode) {
        $helper = "`$f = Join-Path `$env:CLAUDE_PROJECT_DIR '.claude\settings.json'`r`n" +
                  "`$t = [System.IO.File]::ReadAllText(`$f)`r`n" +
                  "if ('$RewriteMode' -eq 'lf') { `$t = `$t -replace ""``r``n"", ""``n"" } else { `$t = `$t -replace 'true', 'false' }`r`n" +
                  "[System.IO.File]::WriteAllText(`$f, `$t)`r`n"
        [System.IO.File]::WriteAllText((Join-Path $BinDir 'rewrite.ps1'), $helper, $Utf8Ascii)
        $body += "powershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0rewrite.ps1`"`r`n"
    }
    if ($CurrentNeedle) {
        $body += "echo %* | findstr /C:`"$CurrentNeedle`" >nul`r`nif not errorlevel 1 echo Plugin is already at the latest version 9.9.9.`r`n"
    }
    $body += if ($FailNeedle) {
        "echo %* | findstr /C:`"$FailNeedle`" >nul`r`nif errorlevel 1 (exit /b 0) else (exit /b 1)`r`n"
    } else {
        "exit /b 0`r`n"
    }
    [System.IO.File]::WriteAllText((Join-Path $BinDir 'claude.cmd'), $body, $Utf8Ascii)
}

function New-Receipt {
    # Stands in for plugin-versions.ps1 via -ReceiptScriptOverride. Prints its own two params so a
    # scenario can confirm update-plugins.ps1 forwarded the SAME -RootOverride/-UserHomeOverride it was
    # itself given, rather than the receipt silently reading a different pair (or none).
    param([Parameter(Mandatory = $true)][string]$Path)
    $body = "param([string]`$RootOverride = '', [string]`$UserHomeOverride = '')`r`nWrite-Host `"FIXTURE-RECEIPT root=`$RootOverride home=`$UserHomeOverride`"`r`nexit 0`r`n"
    [System.IO.File]::WriteAllText($Path, $body, $Utf8)
}

function Set-ResolveFixture {
    <#
        The clone and the installed copies #5095 reads against each other. $Plugins is name -> @(CloneVersion,
        InstalledVersion). The marketplace clone gets a marketplace.json and one plugin.json per name; each
        installed copy lives in the plugin cache with its own plugin.json, and the registry names it for this
        checkout under a LOWER-CASED projectPath (the measured shape: a path differing only in case).
    #>
    param([Parameter(Mandatory = $true)][string]$HomeDir, [Parameter(Mandatory = $true)][string]$RepoDir, [Parameter(Mandatory = $true)][hashtable]$Plugins,
          # -ExactCase writes the record under the checkout's own spelling instead (#5267's fallback).
          [switch]$ExactCase)
    $recPath = if ($ExactCase) { $RepoDir } else { $RepoDir.ToLowerInvariant() }
    $mp = 'ccs-fixture'
    $clone = Join-Path $HomeDir ".claude\plugins\marketplaces\$mp"
    New-Item -ItemType Directory -Path (Join-Path $clone '.claude-plugin') -Force | Out-Null
    $entries = @()
    $recs = @{}
    foreach ($n in $Plugins.Keys) {
        $cv = $Plugins[$n][0]
        $iv = $Plugins[$n][1]
        $pd = Join-Path $clone "plugins\$n\.claude-plugin"
        New-Item -ItemType Directory -Path $pd -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $pd 'plugin.json'), (@{ name = $n; version = $cv } | ConvertTo-Json), $Utf8)
        $entries += @{ name = $n; source = "./plugins/$n" }
        $ip = Join-Path $HomeDir ".claude\plugins\cache\$mp\$n\$iv"
        New-Item -ItemType Directory -Path (Join-Path $ip '.claude-plugin') -Force | Out-Null
        [System.IO.File]::WriteAllText((Join-Path $ip '.claude-plugin\plugin.json'), (@{ name = $n; version = $iv } | ConvertTo-Json), $Utf8)
        $recs["$n@$mp"] = @( @{ scope = 'project'; projectPath = $recPath; installPath = $ip; version = $iv } )
    }
    [System.IO.File]::WriteAllText((Join-Path $clone '.claude-plugin\marketplace.json'),
        (@{ name = $mp; plugins = @($entries) } | ConvertTo-Json -Depth 6), $Utf8)
    Set-InstallRecords -HomeDir $HomeDir -Records $recs
}

function Invoke-UP {
    <#
        Runs the real script end to end: PATH is prepended with the fixture's own bin dir (so 'claude'
        resolves to the shim, never a real install) for the duration of the call only, and restored in
        a finally exactly like Invoke-PV restores CLAUDE_PROJECT_DIR in plugin-versions.tests.ps1.
    #>
    param(
        [Parameter(Mandatory = $true)][string]$Repo,
        [Parameter(Mandatory = $true)][string]$UserHome,
        [Parameter(Mandatory = $true)][string]$BinDir,
        [Parameter(Mandatory = $true)][string]$ReceiptPath,
        [switch]$DryRun
    )
    $prevPath = $env:PATH
    $prevProj = $env:CLAUDE_PROJECT_DIR
    $env:PATH = "$BinDir;$prevPath"
    $env:CLAUDE_PROJECT_DIR = $Repo
    try {
        $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script,
               '-RootOverride', $Repo, '-UserHomeOverride', $UserHome,
               '-ReceiptScriptOverride', $ReceiptPath)
        if ($DryRun) { $a += '-DryRun' }
        $run = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a -Utf8
        $joined = ($run.Output | ForEach-Object { "$_" }) -join "`n"
        return [pscustomobject]@{
            Code   = $run.ExitCode
            Text   = $joined
            Squish = ($joined -replace '\s', '')
        }
    } finally {
        $env:PATH = $prevPath
        if ($null -eq $prevProj) { Remove-Item Env:\CLAUDE_PROJECT_DIR -ErrorAction SilentlyContinue }
        else { $env:CLAUDE_PROJECT_DIR = $prevProj }
    }
}

$ID1 = 'dkj-specialists-alpha@ccs-fixture'
$ID2 = 'dkj-repo-workflow@ccs-fixture'

try {
    Write-Host "== update-plugins.tests: scripts/task/update-plugins.ps1 ==" -ForegroundColor Cyan
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture }
    New-Item -ItemType Directory -Path $Fixture -Force | Out-Null

    # --- 1. two plugins, one marketplace, no failures ------------------------------------------
    Write-Host "1. two plugins, one marketplace, no failures" -ForegroundColor Cyan
    $c = New-Case 'ok'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-HereRecords -Case $c -Ids @($ID1, $ID2)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '1: exit 0'
    Assert-Has $r 'CLAUDE-SHIM-CALLED plugin marketplace update ccs-fixture' '1: the marketplace was refreshed'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '1: plugin 1 was updated, --scope project'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope project" '1: plugin 2 was updated, --scope project'
    Assert-Has $r "FIXTURE-RECEIPT root=$($c.Repo) home=$($c.Home)" '1: the receipt ran with the SAME -RootOverride/-UserHomeOverride'
    Assert-Summary $r '1 marketplace(s) refreshed' '1: summary counts one marketplace'
    Assert-Summary $r '2 plugin(s) updated, 0 failed' '1: summary counts both plugins, zero failed'

    # --- 2. -DryRun: printed, never executed, no receipt ---------------------------------------
    Write-Host "2. -DryRun prints the commands and runs none of them" -ForegroundColor Cyan
    $c = New-Case 'dryrun'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-HereRecords -Case $c -Ids @($ID1)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '2: exit 0'
    Assert-Has   $r 'claude plugin marketplace update ccs-fixture' '2: the marketplace command is printed'
    Assert-Has   $r "claude plugin update $ID1 --scope project" '2: the plugin update command is printed'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '2: the shim never ran -- nothing was actually executed'
    Assert-Lacks $r 'FIXTURE-RECEIPT'    '2: no receipt either -- nothing changed for it to report on'

    # --- 3. no plugins enabled -------------------------------------------------------------------
    Write-Host "3. no plugins enabled" -ForegroundColor Cyan
    $c = New-Case 'none'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @()
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '3: exit 0'
    Assert-Has   $r 'Nothing to update' '3: says so plainly'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '3: the shim never ran'
    Assert-Lacks $r 'FIXTURE-RECEIPT'    '3: no receipt either'

    # --- 4. one malformed id among two valid enables --------------------------------------------
    Write-Host "4. one malformed id is skipped, the valid ones still update" -ForegroundColor Cyan
    $c = New-Case 'badid'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    $bad = 'Not A Slug@ccs-fixture'
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $bad)
    Set-HereRecords -Case $c -Ids @($ID1)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '4: exit 0 -- the valid id still updated cleanly'
    Assert-Has $r 'Skipped' '4: a Skipped line is printed'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '4: the valid id was still updated'
    Assert-Lacks $r "plugin update $bad" '4: the malformed id was never handed to the CLI'

    # --- 5. every enabled id is malformed ----------------------------------------------------------
    Write-Host "5. every enabled id is malformed -> nothing left to update" -ForegroundColor Cyan
    $c = New-Case 'allbad'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @('Not A Slug@ccs-fixture')
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '5: exit 1'
    Assert-Has   $r 'Nothing left to update' '5: says so plainly'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '5: the shim never ran -- there is no valid target, not even a marketplace refresh'
    Assert-Lacks $r 'FIXTURE-RECEIPT'    '5: no receipt either'

    # --- 6. the marketplace refresh fails, plugin updates run anyway ---------------------------
    Write-Host "6. the marketplace refresh fails -- plugin updates still run, receipt still runs" -ForegroundColor Cyan
    $c = New-Case 'mktfail'
    New-ClaudeShim -BinDir $c.Bin -FailNeedle 'marketplace update ccs-fixture'
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-HereRecords -Case $c -Ids @($ID1)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '6: exit 1'
    Assert-Has $r 'FAILED' '6: a FAILED line is printed for the marketplace refresh'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '6: the plugin update ran anyway -- one failure does not skip the rest'
    Assert-Has $r 'FIXTURE-RECEIPT' '6: the receipt still ran'
    Assert-Has $r '1 marketplace refresh(es) failed, 0 plugin update(s) failed' '6: the summary attributes the failure correctly'

    # --- 6b-6d. a failed refresh is judged by the clone (#3406) ---------------------------------
    # The measured case: EBUSY on the clone's rename while the clone was already at origin's HEAD.
    Write-Host "6b-6d. a failed refresh whose clone is already at origin's HEAD is a warning (#3406)" -ForegroundColor Cyan
    $c = New-Case 'mktcurrent'
    $origin = Join-Path $c.Home 'origin.git'
    $clone = Join-Path $c.Home '.claude\plugins\marketplaces\ccs-fixture'
    # Through Invoke-NativeCapture: under 'Stop' a bare & git turns git's stderr chatter into a throw.
    $fg = { param([string[]]$A) Invoke-NativeCapture -FilePath 'git' -Arguments $A }
    $null = & $fg @('init', '-q', '--bare', $origin)
    $null = & $fg @('clone', '-q', $origin, $clone)
    $null = & $fg @('-C', $clone, '-c', 'user.name=t', '-c', 'user.email=t@t', 'commit', '-q', '--allow-empty', '-m', 'one')
    $null = & $fg @('-C', $clone, 'push', '-q', 'origin', 'HEAD')
    $branchRef = (@((& $fg @('-C', $clone, 'symbolic-ref', 'HEAD')).Output) -join '').Trim()
    $null = & $fg @('-C', $origin, 'symbolic-ref', 'HEAD', $branchRef)
    $ebusy = "@echo off`r`necho CLAUDE-SHIM-CALLED %*`r`necho %* | findstr /C:`"marketplace update`" >nul`r`nif errorlevel 1 (exit /b 0)`r`necho EBUSY: resource busy or locked, rename`r`nexit /b 1`r`n"
    [System.IO.File]::WriteAllText((Join-Path $c.Bin 'claude.cmd'), $ebusy, $Utf8Ascii)
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-HereRecords -Case $c -Ids @($ID1)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 0 $r.Code '6b: exit 0 -- the clone is at origin''s HEAD, so nothing is out of date'
    Assert-Has $r 'already at its origin''s HEAD' '6b: the refresh is reported as a warning naming why'
    Assert-Lacks $r 'FAILED' '6b: and no FAILED line'
    Assert-Has $r '1 of them already current after a failed refresh' '6b: the summary says so'

    # 6c: origin moves on -- the same failure is a failure again, and the EBUSY line names its holder.
    $side = Join-Path $c.Home 'side'
    $null = & $fg @('clone', '-q', $origin, $side)
    $null = & $fg @('-C', $side, '-c', 'user.name=t', '-c', 'user.email=t@t', 'commit', '-q', '--allow-empty', '-m', 'two')
    $null = & $fg @('-C', $side, 'push', '-q', 'origin', 'HEAD')
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '6c: exit 1 -- the clone is behind origin'
    Assert-Has $r 'FAILED' '6c: the refresh is FAILED'
    Assert-Has $r 'the clone is locked (EBUSY)' '6d: and an EBUSY failure names the lock and its likely holder'

    # --- 7. one of two plugin updates fails ------------------------------------------------------
    Write-Host "7. one plugin update fails -- the other still runs, receipt still runs" -ForegroundColor Cyan
    $c = New-Case 'updfail'
    New-ClaudeShim -BinDir $c.Bin -FailNeedle "plugin update $ID2"
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-HereRecords -Case $c -Ids @($ID1, $ID2)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '7: exit 1'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '7: the OTHER plugin still updated'
    Assert-Has $r 'FAILED' '7: a FAILED line names the failing update'
    Assert-Has $r 'FIXTURE-RECEIPT' '7: the receipt still ran'
    Assert-Has $r '0 marketplace refresh(es) failed, 1 plugin update(s) failed' '7: the summary attributes the failure correctly'

    # --- 8. two distinct marketplaces, refreshed in ordinal order -------------------------------
    Write-Host "8. two distinct marketplaces are both refreshed, in ordinal order" -ForegroundColor Cyan
    $c = New-Case 'twomkt'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    $idA = 'some-plugin@aaa-marketplace'
    $idB = 'some-plugin@zzz-marketplace'
    Set-Enabled -RepoDir $c.Repo -Ids @($idB, $idA)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '8: exit 0'
    Assert-Has    $r 'CLAUDE-SHIM-CALLED plugin marketplace update aaa-marketplace' '8: the first marketplace was refreshed'
    Assert-Has    $r 'CLAUDE-SHIM-CALLED plugin marketplace update zzz-marketplace' '8: the second marketplace was refreshed'
    Assert-Before $r 'update aaa-marketplace' 'update zzz-marketplace' '8: refreshed in ordinal order'

    # --- 9. the scope comes from the install record, per plugin (#1986) -------------------------
    #     THE SCENARIO THIS ISSUE WAS MEASURED IN, with both halves in ONE run so the per-plugin-ness
    #     is what is being asserted rather than a global switch: a machine-wide (pathless) record and a
    #     record for this checkout, side by side. Before #1986 both got '--scope project' and the
    #     machine-wide one was refused by the CLI -- never updated, and the run exited 1 with nothing
    #     actually wrong on the machine.
    Write-Host "9. the scope is read off the install record, per plugin" -ForegroundColor Cyan
    $c = New-Case 'scopes'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'user' } )
        $ID2 = @( @{ scope = 'project'; projectPath = $c.Repo } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '9: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope user" '9: the machine-wide plugin is updated at USER scope -- the command that can actually move it'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope project" '9: the plugin installed here keeps project scope'
    Assert-Lacks $r "plugin update $ID1 --scope project" '9: and the machine-wide plugin is NOT handed the scope it is not installed at'
    Assert-Lacks $r 'Scope could not be read' '9: both scopes were read, so no fallback block is printed'

    # --- 10. -DryRun prints the same per-plugin scopes ------------------------------------------
    #     The printed line is what a reader PASTES, so it has to carry the same scope the exec path
    #     would use -- a dry run that prints a command different from the one it would run is worse
    #     than no dry run. Nothing is appended to these lines either, which is why the assertion is on
    #     the exact command text.
    Write-Host "10. -DryRun prints the per-plugin scope, paste-ready" -ForegroundColor Cyan
    $c = New-Case 'scopes-dry'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-InstallRecords -HomeDir $c.Home -Records @{ $ID1 = @( @{ scope = 'local'; projectPath = $c.Repo } ) }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '10: exit 0'
    Assert-Has   $r "claude plugin update $ID1 --scope local" '10: the printed command carries the record''s own scope'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '10: and still nothing ran'

    # --- 11. an administration that cannot answer: the fallback, and it SAYS so ------------------
    #     'project' is what this run has always used and still uses; what changed is that the reader is
    #     told it was a fallback rather than a reading. The block is printed ABOVE step 1, so it cannot
    #     scroll past inside step 2's own output -- which is where the #1986 failure was hiding.
    Write-Host "11. a record with no scope: project, with the reason stated" -ForegroundColor Cyan
    $c = New-Case 'scopes-silent'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-InstallRecords -HomeDir $c.Home -Records @{ $ID1 = @( @{ projectPath = $c.Repo } ) }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '11: exit 0'
    Assert-Has $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '11: falls back to project, exactly as before'
    Assert-Has $r 'Scope could not be read from the install administration for 1 plugin(s)' '11: and the fallback is stated rather than silent'
    Assert-Has $r 'states no scope' '11: the line names what the administration failed to say'
    Assert-Before $r 'Scope could not be read' 'Step 1/3' '11: stated BEFORE step 1, so it cannot scroll past inside step 2'

    # --- 12. a path-less user-scope record BESIDE this checkout's own: both are updated (#2459) ----
    #     The measured state: a project record and a path-less user record for the same plugin, at
    #     the SAME version before the run. Only the project record used to move, and the receipt then
    #     called the path-less one behind. No version is written here on purpose -- the update is not
    #     gated on one, because the gap only opens after step 2 has moved the checkout's record.
    Write-Host "12. a path-less user-scope shadow beside a checkout record is updated too" -ForegroundColor Cyan
    $c = New-Case 'shadow'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'project'; projectPath = $c.Repo }, @{ scope = 'user' } )
        $ID2 = @( @{ scope = 'project'; projectPath = $c.Repo }, @{ scope = 'managed' } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '12: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '12: the checkout''s own record is updated'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope user" '12: AND the path-less user-scope record beside it'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope project" '12: the other plugin''s own record is updated'
    Assert-Lacks $r "plugin update $ID2 --scope managed" '12: a path-less MANAGED record is not this run''s to move'
    Assert-Lacks $r "plugin update $ID2 --scope user" '12: and no user-scope call is invented where no user record exists'
    Assert-Summary $r '2 plugin(s) updated (plus 1 path-less user-scope record(s)), 0 failed' '12: the summary counts the shadow separately'

    # --- 13. -DryRun prints the shadow's command too ------------------------------------------------
    Write-Host "13. -DryRun prints the shadow's command too" -ForegroundColor Cyan
    $c = New-Case 'shadow-dry'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'project'; projectPath = $c.Repo }, @{ scope = 'user' } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '13: exit 0'
    Assert-Has   $r "claude plugin update $ID1 --scope project" '13: the checkout record''s command is printed'
    Assert-Has   $r "claude plugin update $ID1 --scope user" '13: and the shadow''s command beside it'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '13: and nothing ran'

    # --- 14. NO record for this checkout: install, never update (#2560) ------------------------------
    #     The measured state: a plugin enabled declaratively only, while ANOTHER checkout holds a
    #     project-scope record for it. `update --scope project` moved that other checkout's record and
    #     the run said "updated". The other path is written into the fixture on purpose -- it is what
    #     the CLI found -- and the plugin that IS installed here still gets its ordinary update.
    Write-Host "14. no record for this checkout: installed here, never updated elsewhere" -ForegroundColor Cyan
    $c = New-Case 'norecord'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    $other = Join-Path $Fixture 'norecord\other-checkout'
    New-Item -ItemType Directory -Path $other -Force | Out-Null
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'project'; projectPath = $other } )
        $ID2 = @( @{ scope = 'project'; projectPath = $c.Repo } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '14: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin install $ID1 --scope project" '14: the plugin with no record here is INSTALLED into this checkout'
    Assert-Lacks $r "plugin update $ID1" '14: and is never handed to update, which moved another checkout''s record'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope project" '14: the plugin installed here is still updated'
    Assert-Summary $r '1 plugin(s) updated, 1 installed into this checkout (it had no install record), 0 failed' '14: the summary counts the install apart from the update'

    # --- 15. -DryRun prints the install command, paste-ready ------------------------------------------
    Write-Host "15. -DryRun prints the install command for a plugin with no record here" -ForegroundColor Cyan
    $c = New-Case 'norecord-dry'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '15: exit 0'
    Assert-Has   $r "claude plugin install $ID1 --scope project" '15: the install command is printed'
    Assert-Lacks $r "plugin update $ID1" '15: and no update command beside it'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '15: and nothing ran'

    # --- 16. a call that moved nothing is not counted as an update (#2728) ----------------------------
    #     Measured in a consumer on 5.12.0: every call printed "is already at the latest version" and the
    #     summary still said "5 plugin(s) updated", because it counted calls. One plugin current, one moved.
    Write-Host "16. an already-current plugin is counted apart from an updated one" -ForegroundColor Cyan
    $c = New-Case 'current'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle $ID1
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-HereRecords -Case $c -Ids @($ID1, $ID2)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '16: exit 0 -- a plugin already current is not a failure'
    Assert-Has   $r 'already at the latest version 9.9.9' '16: the shim printed the no-op sentence for plugin 1'
    Assert-Summary $r '1 plugin(s) updated, 1 already at the latest version, 0 failed' '16: the summary counts the no-op apart from the update'
    Assert-Lacks $r '2 plugin(s) updated' '16: and no longer counts the no-op call as an update'

    # --- 21. this checkout's OWN records disagree on scope: each scope is updated (#3049) -----------
    #     The measured state: a 'project' and a 'local' record for one plugin, both naming this
    #     checkout. Only 'project' used to move, under "0 failed". A path-less user shadow beside them
    #     is written too: the disagreement used to hide it from the #2459 loop as well.
    Write-Host "21. disagreeing records for this checkout: every scope is updated" -ForegroundColor Cyan
    $c = New-Case 'split'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $ID2)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'project'; projectPath = $c.Repo }, @{ scope = 'local'; projectPath = $c.Repo }, @{ scope = 'user' } )
        $ID2 = @( @{ scope = 'local'; projectPath = $c.Repo }, @{ scope = 'managed'; projectPath = $c.Repo } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '21: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '21: the project record is updated'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope local" '21: AND the local record beside it'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope user" '21: and the path-less user shadow is no longer hidden by the disagreement'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope local" '21: a local record beside a managed one is updated at its own scope'
    Assert-Lacks $r "plugin update $ID2 --scope managed" '21: a managed record is never this run''s to move'
    Assert-Lacks $r "plugin update $ID2 --scope project" '21: and no project call is invented where no project record exists'
    Assert-Lacks $r 'falling back to project' '21: no fallback is claimed -- the scopes were read, not guessed'
    Assert-Has   $r '2 plugin(s) have install records for this checkout that disagree on scope' '21: the disagreement is named, for both plugins'
    Assert-Before $r 'disagree on scope' 'Step 1/3' '21: named BEFORE step 1, like the scope notes'
    Assert-Summary $r '2 plugin(s) updated (plus 1 other-scope record(s) for this checkout, 1 path-less user-scope record(s)), 0 failed' '21: the summary counts the second scope separately'

    # --- 22. -DryRun prints every scope's command ------------------------------------------------------
    Write-Host "22. -DryRun prints every disagreeing scope's command" -ForegroundColor Cyan
    $c = New-Case 'split-dry'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'project'; projectPath = $c.Repo }, @{ scope = 'local'; projectPath = $c.Repo } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '22: exit 0'
    Assert-Has   $r "claude plugin update $ID1 --scope project" '22: the project command is printed'
    Assert-Has   $r "claude plugin update $ID1 --scope local" '22: and the local one beside it'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '22: and nothing ran'

    # --- 23. a 'user' record for this checkout beside a path-less user one: one user call, not two ---
    Write-Host "23. a user-scope sibling and a path-less user shadow are one call" -ForegroundColor Cyan
    $c = New-Case 'split-user'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-InstallRecords -HomeDir $c.Home -Records @{
        $ID1 = @( @{ scope = 'local'; projectPath = $c.Repo }, @{ scope = 'user'; projectPath = $c.Repo }, @{ scope = 'user' } )
    }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '23: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope local" '23: the local record is updated'
    $userCalls = ([regex]::Matches($r.Text, [regex]::Escape("CLAUDE-SHIM-CALLED plugin update $ID1 --scope user"))).Count
    Assert-Equal 1 $userCalls '23: the user scope is updated exactly once'
    Assert-Lacks $r 'path-less user-scope record(s)' '23: and no shadow is counted for it'

    # --- 24. a retired id is named and skipped, never counted as a failed update (#3055) ------------
    Write-Host "24. a retired plugin id is skipped with its successor, never FAILED" -ForegroundColor Cyan
    $old = 'dkj-policy-bwj@ccs-fixture'
    $c = New-Case 'retired'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1, $old)
    Set-HereRecords -Case $c -Ids @($ID1, $old)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '24: exit 0 -- a retired id is not a failure'
    Assert-Has   $r "$old -- renamed to dkj-repo-workflow-bwj@ccs-fixture" '24: the retired id is named with its successor'
    Assert-Has   $r 'claude plugin install dkj-repo-workflow-bwj@ccs-fixture --scope project' '24: and the repair is the successor install'
    . (Join-Path $PSScriptRoot '..\lib\claude-md-import-lib.ps1')
    Assert-Has   $r (Get-RetiredExtensionRepair -Name 'dkj-policy-bwj' -Marketplace 'ccs-fixture') '24: and it is the lib''s one repair sentence (#3056)'
    Assert-Lacks $r "CLAUDE-SHIM-CALLED plugin update $old" '24: the retired id is never handed to the CLI'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '24: the current id still updates'
    Assert-Summary $r '1 retired id(s) skipped, 0 failed' '24: the summary counts the skip, zero failed'

    $c = New-Case 'retired-only'
    New-ClaudeShim -BinDir $c.Bin
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($old)
    Set-HereRecords -Case $c -Ids @($old)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 0 $r.Code '24: only a retired id enabled -> exit 0, nothing was attempted'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '24: and the CLI never ran'

    # --- 17-19. -AllCheckouts: the sweep over every checkout in the install administration ---------
    #     One fixture home holding records for five folders: a clean checkout on its trunk (runs), one on
    #     a feature branch (skipped -- #1890's mid-work branch), one with uncommitted .claude/ changes
    #     (skipped), one with no origin/HEAD (skipped, with the repair command), and one that is gone
    #     (counted, not listed).
    $sweep = Join-Path $Fixture 'sweep dir'   # a space: the quoting risk of the child's -File/-RootOverride
    $sweepHome = Join-Path $sweep 'home'
    $sweepBin = Join-Path $sweep 'bin'
    $sweepReceipt = Join-Path $sweep 'receipt.ps1'
    New-Item -ItemType Directory -Path $sweepHome, $sweepBin -Force | Out-Null
    New-ClaudeShim -BinDir $sweepBin
    New-Receipt -Path $sweepReceipt

    function New-SweepCheckout {
        # A git checkout with $ID1 enabled and COMMITTED (an untracked settings.json would read as a
        # dirty .claude/), origin/HEAD pointing at main unless -NoOriginHead, on $Branch.
        param([string]$Name, [string]$Branch = 'main', [switch]$NoOriginHead, [switch]$DirtyClaude, [switch]$SourceShaped, [switch]$CrlfCommitted)
        $dir = Join-Path $sweep $Name
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        Set-Enabled -RepoDir $dir -Ids @($ID1)
        if ($SourceShaped) {
            # Shaped like the source repo -- a marketplace.json and its own copy of the script -- with an
            # origin that is NOT the source: the sweep must skip it rather than execute that copy.
            New-Item -ItemType Directory -Path (Join-Path $dir '.claude-plugin'), (Join-Path $dir 'scripts\task') -Force | Out-Null
            [System.IO.File]::WriteAllText((Join-Path $dir '.claude-plugin\marketplace.json'), '{}', $Utf8)
            [System.IO.File]::WriteAllText((Join-Path $dir 'scripts\task\update-plugins.ps1'), "Write-Host 'PLANTED-COPY-RAN'`r`n", $Utf8)
        }
        $g = @('-C', $dir, '-c', 'user.name=t', '-c', 'user.email=t@example.invalid', '-c', 'commit.gpgsign=false')
        Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'init', '-q', '-b', 'main') -DiscardStderr | Out-Null
        # The CRLF settings.json (ConvertTo-Json writes CRLF on 5.1) is committed AS CRLF whatever the
        # machine's global autocrlf says, so an LF rewrite is a line-ending-only change (#3792).
        if ($CrlfCommitted) {
            Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'config', 'core.autocrlf', 'false') -DiscardStderr | Out-Null
        }
        Invoke-NativeCapture -FilePath 'git' -Arguments ($g + @('add', '-A')) -DiscardStderr | Out-Null
        Invoke-NativeCapture -FilePath 'git' -Arguments ($g + @('commit', '-q', '-m', 'init')) -DiscardStderr | Out-Null
        Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'update-ref', 'refs/remotes/origin/main', 'HEAD') -DiscardStderr | Out-Null
        if (-not $NoOriginHead) {
            Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'symbolic-ref', 'refs/remotes/origin/HEAD', 'refs/remotes/origin/main') -DiscardStderr | Out-Null
        }
        if ($SourceShaped) {
            Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'remote', 'add', 'origin', 'https://github.com/someone-else/dkj-claude-plugins.git') -DiscardStderr | Out-Null
        }
        if ($Branch -ne 'main') {
            Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $dir, 'checkout', '-q', '-b', $Branch) -DiscardStderr | Out-Null
        }
        # A change to the TRACKED settings.json: settings.local.json is commonly gitignored, so writing
        # that one would leave the tree clean and prove nothing.
        if ($DirtyClaude) { Set-Enabled -RepoDir $dir -Ids @($ID1, $ID2) }
        return $dir
    }

    $clean   = New-SweepCheckout -Name 'clean'
    $onFeat  = New-SweepCheckout -Name 'onfeat' -Branch 'feat/mid-work'
    $dirty   = New-SweepCheckout -Name 'dirty' -DirtyClaude
    $noHead  = New-SweepCheckout -Name 'nohead' -NoOriginHead
    $shaped  = New-SweepCheckout -Name 'shaped' -SourceShaped
    $goneDir = Join-Path $sweep 'gone'
    $recs = @()
    foreach ($p in @($clean, $onFeat, $dirty, $noHead, $shaped, $goneDir)) { $recs += @{ scope = 'project'; projectPath = $p } }
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = $recs }

    function Invoke-UPAll {
        param([switch]$DryRun, [string]$RootOverride = '')
        $prevPath = $env:PATH
        $env:PATH = "$sweepBin;$prevPath"
        Push-Location -LiteralPath $sweep
        try {
            $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-AllCheckouts',
                   '-UserHomeOverride', $sweepHome, '-ReceiptScriptOverride', $sweepReceipt)
            if ($DryRun) { $a += '-DryRun' }
            if ($RootOverride) { $a += @('-RootOverride', $RootOverride) }
            $run = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a -Utf8
            $joined = ($run.Output | ForEach-Object { "$_" }) -join "`n"
            return [pscustomobject]@{ Code = $run.ExitCode; Text = $joined; Squish = ($joined -replace '\s', '') }
        } finally {
            Pop-Location
            $env:PATH = $prevPath
        }
    }

    Write-Host "17. -AllCheckouts runs the clean checkout on its trunk and skips the other four" -ForegroundColor Cyan
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '17: exit 0 -- a skip is not a failure'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '17: the clean checkout was updated'
    Assert-Has   $r "FIXTURE-RECEIPT root=$clean" '17: its child run was handed ITS OWN root, not the caller''s or the session''s'
    Assert-Has   $r "skipped $onFeat -- on branch 'feat/mid-work', not on its trunk 'main'" '17: the checkout on a feature branch is skipped'
    Assert-Has   $r "skipped $dirty -- uncommitted changes under .claude/" '17: the checkout with a dirty .claude/ is skipped'
    Assert-Has   $r "skipped $noHead -- its trunk cannot be read (origin/HEAD is not set)" '17: the checkout with no origin/HEAD is skipped'
    Assert-Has   $r 'remote set-head origin --auto' '17: ...and handed the command that repairs it'
    Assert-Has   $r '1 install record path(s) name a folder that is gone' '17: the gone folder is counted into one line'
    Assert-Lacks $r "==== $goneDir" '17: ...and is never run'
    Assert-Has   $r "skipped $shaped -- it carries its own update-plugins.ps1 but is not an unmodified checkout of the source repo" '17: a checkout merely shaped like the source repo is skipped'
    Assert-Lacks $r 'PLANTED-COPY-RAN' '17: ...and its own script is never executed'
    Assert-Has   $r '1 checkout(s) run, 4 skipped, 0 failed' '17: the sweep summary counts the run, the skips and the failures'
    Assert-Equal 1 ([regex]::Matches($r.Text, 'CLAUDE-SHIM-CALLED plugin update').Count) '17: exactly one checkout reached the CLI'

    Write-Host "18. -AllCheckouts -DryRun prints the clean checkout's commands and runs nothing" -ForegroundColor Cyan
    $r = Invoke-UPAll -DryRun
    Assert-CleanExit -Run $r -Label '18: exit 0'
    Assert-Has   $r "claude plugin update $ID1 --scope project" '18: the clean checkout''s command is printed'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '18: and nothing ran'
    Assert-Has   $r "dry-run $clean" '18: the summary marks it as a dry run'

    Write-Host "19. -AllCheckouts with -RootOverride is refused" -ForegroundColor Cyan
    $r = Invoke-UPAll -RootOverride $clean
    Assert-Equal 1 $r.Code '19: exit 1'
    Assert-Has   $r '-AllCheckouts and -RootOverride cannot be combined' '19: the refusal says why'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '19: and nothing ran'

    Write-Host "20. -AllCheckouts reports a checkout whose run failed, and exits 1" -ForegroundColor Cyan
    New-ClaudeShim -BinDir $sweepBin -FailNeedle 'plugin update'
    $r = Invoke-UPAll
    Assert-Equal 1 $r.Code '20: exit 1'
    Assert-Has   $r "FAILED $clean -- exit 1" '20: the summary names the failed checkout and its exit code'
    Assert-Has   $r '0 checkout(s) run, 4 skipped, 1 failed' '20: and counts it as failed, not run'
    New-ClaudeShim -BinDir $sweepBin

    # --- 25-26. -AllCheckouts after a run that rewrote .claude/ (#3792) ---------------------------
    #     The real CLI rewrote a CRLF settings.json with LF: ` M` in git status, every diff empty. The
    #     sweep must restore that, and must still name a checkout whose .claude/ changed for real.
    function Get-Porcelain {
        param([string]$Dir)
        return @(@((Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $Dir, 'status', '--porcelain', '--', '.claude') -DiscardStderr).Output) | Where-Object { "$_".Trim() })
    }
    $eolDir = New-SweepCheckout -Name 'eol' -CrlfCommitted
    $eolFile = Join-Path $eolDir '.claude\settings.json'
    $eolBytes = [System.IO.File]::ReadAllText($eolFile)
    Assert-True ($eolBytes -match '\r\n')'25: precondition -- the committed settings.json is CRLF'
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $eolDir }) }

    Write-Host "25. -AllCheckouts restores a line-ending-only rewrite of .claude/ instead of asking for a commit" -ForegroundColor Cyan
    New-ClaudeShim -BinDir $sweepBin -RewriteMode 'lf'
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '25: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '25: the checkout was updated'
    Assert-Has   $r 'without changing its meaning (line endings, key order or a final newline) -- restored to the committed bytes' '25: the restore is said out loud'
    Assert-Lacks $r 'review and commit' '25: and no commit is asked for'
    Assert-Equal 0 (Get-Porcelain -Dir $eolDir).Count '25: .claude/ reads clean afterwards'
    Assert-Equal $eolBytes ([System.IO.File]::ReadAllText($eolFile)) '25: settings.json holds its committed CRLF bytes again'

    Write-Host "26. -AllCheckouts still names a checkout whose .claude/ changed for real, and leaves it" -ForegroundColor Cyan
    New-ClaudeShim -BinDir $sweepBin -RewriteMode 'content'
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '26: exit 0'
    Assert-Has   $r "updated $eolDir -- left uncommitted changes under .claude/" '26: the real change is named in the summary'
    Assert-Lacks $r 'restored to the committed bytes' '26: and nothing is restored'
    Assert-Equal 1 (Get-Porcelain -Dir $eolDir).Count '26: the change is left in place'
    New-ClaudeShim -BinDir $sweepBin

    # --- 27-29. A rewrite that changes key order or a final newline only (#3979) -------------------
    #     The CLI moved `enabledPlugins` to the end of the object and added a final newline: the same
    #     value, a non-empty diff even with CR-at-EOL ignored. Two top-level keys, so the order can move.
    $ordDir = New-SweepCheckout -Name 'order' -CrlfCommitted
    $ordFile = Join-Path $ordDir '.claude\settings.json'
    [System.IO.File]::WriteAllText($ordFile, "{`r`n  `"enabledPlugins`": { `"$ID1`": true },`r`n  `"statusLine`": { `"type`": `"command`", `"command`": `"x`" }`r`n}", $Utf8)
    $gOrd = @('-C', $ordDir, '-c', 'user.name=t', '-c', 'user.email=t@example.invalid', '-c', 'commit.gpgsign=false')
    Invoke-NativeCapture -FilePath 'git' -Arguments ($gOrd + @('commit', '-q', '-am', 'two keys')) -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $ordDir, 'update-ref', 'refs/remotes/origin/main', 'HEAD') -DiscardStderr | Out-Null
    $ordBytes = [System.IO.File]::ReadAllText($ordFile)
    Assert-Equal 0 (Get-Porcelain -Dir $ordDir).Count '27: precondition -- the two-key settings.json is committed'
    $ordRewrite = Join-Path $sweep 'order-rewrite.ps1'
    [System.IO.File]::WriteAllText($ordRewrite, (Get-OrderRewriteScript), $Utf8Ascii)
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $ordDir }) }

    Write-Host "27. -AllCheckouts restores a run's key-order and final-newline rewrite instead of asking for a commit" -ForegroundColor Cyan
    New-ClaudeShim -BinDir $sweepBin -RewriteMode 'order'
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '27: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '27: the checkout was updated'
    Assert-Has   $r 'without changing its meaning' '27: the restore is said out loud'
    Assert-Lacks $r 'review and commit' '27: and no commit is asked for'
    Assert-Equal 0 (Get-Porcelain -Dir $ordDir).Count '27: .claude/ reads clean afterwards'
    Assert-Equal $ordBytes ([System.IO.File]::ReadAllText($ordFile)) '27: settings.json holds its committed bytes again'
    New-ClaudeShim -BinDir $sweepBin

    Write-Host "28. -AllCheckouts -DryRun names an earlier key-order rewrite as one it would restore, and writes nothing" -ForegroundColor Cyan
    & powershell -NoProfile -ExecutionPolicy Bypass -File $ordRewrite -File $ordFile
    Assert-Equal 1 (Get-Porcelain -Dir $ordDir).Count '28: precondition -- an earlier rewrite left settings.json modified'
    $r = Invoke-UPAll -DryRun
    Assert-CleanExit -Run $r -Label '28: exit 0'
    Assert-Lacks $r "skipped $ordDir" '28: the checkout is not skipped'
    Assert-Has   $r 'would be restored to the committed bytes before the run' '28: the restore is announced'
    Assert-Equal 1 (Get-Porcelain -Dir $ordDir).Count '28: and nothing was written'

    Write-Host "29. -AllCheckouts restores an earlier key-order rewrite before the run instead of skipping the checkout" -ForegroundColor Cyan
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '29: exit 0'
    Assert-Lacks $r "skipped $ordDir" '29: the checkout is not skipped'
    Assert-Has   $r 'restored to the committed bytes before the run' '29: the restore is said out loud'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '29: and the checkout was updated'
    Assert-Equal 0 (Get-Porcelain -Dir $ordDir).Count '29: .claude/ reads clean afterwards'
    Assert-Equal $ordBytes ([System.IO.File]::ReadAllText($ordFile)) '29: settings.json holds its committed bytes again'

    # --- 30-33. -AllCheckouts brings a stale trunk up to origin first (#4681) ----------------------
    #     A real bare 'origin' and a seed clone that pushes to it. A checkout cloned from it falls behind
    #     when the seed pushes a commit that enables a second plugin id (standing in for a rename): the
    #     sweep must fast-forward it before the child runs, so the child sees the NEW settings.
    $gx = @('-c', 'user.name=t', '-c', 'user.email=t@example.invalid', '-c', 'commit.gpgsign=false')
    function Invoke-Git { param([string[]]$GitArgs) Invoke-NativeCapture -FilePath 'git' -Arguments $GitArgs -DiscardStderr | Out-Null }
    function New-StaleSetup {
        # Returns @{ Seed; Checkout }: origin one commit ahead of Checkout, which is clean on main.
        param([string]$Name)
        $bare = Join-Path $sweep "$Name-origin.git"
        $seed = Join-Path $sweep "$Name-seed"
        $co   = Join-Path $sweep "$Name-checkout"
        Invoke-Git @('init', '-q', '--bare', '-b', 'main', $bare)
        New-Item -ItemType Directory -Path $seed -Force | Out-Null
        Invoke-Git @('-C', $seed, 'init', '-q', '-b', 'main')
        Set-Enabled -RepoDir $seed -Ids @($ID1)
        Invoke-Git (@('-C', $seed) + $gx + @('add', '-A'))
        Invoke-Git (@('-C', $seed) + $gx + @('commit', '-q', '-m', 'first'))
        Invoke-Git @('-C', $seed, 'remote', 'add', 'origin', $bare)
        Invoke-Git @('-C', $seed, 'push', '-q', 'origin', 'main')
        Invoke-Git @('clone', '-q', $bare, $co)
        Set-Enabled -RepoDir $seed -Ids @($ID1, $ID2)
        Invoke-Git (@('-C', $seed) + $gx + @('commit', '-q', '-am', 'enable the second id'))
        Invoke-Git @('-C', $seed, 'push', '-q', 'origin', 'main')
        return @{ Seed = $seed; Checkout = $co }
    }

    $stale = New-StaleSetup -Name 'stale'
    $stCo = $stale.Checkout
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $stCo }); $ID2 = @(@{ scope = 'project'; projectPath = $stCo }) }

    Write-Host "30. -AllCheckouts -DryRun says it would fast-forward a stale trunk, and moves nothing" -ForegroundColor Cyan
    $headBefore = (Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $stCo, 'rev-parse', 'HEAD') -DiscardStderr).Output | Select-Object -First 1
    $r = Invoke-UPAll -DryRun
    Assert-CleanExit -Run $r -Label '30: exit 0'
    Assert-Has   $r "would fast-forward the trunk 1 commit(s) to origin before the run" '30: the fast-forward is announced'
    Assert-Equal "$headBefore" "$((Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $stCo, 'rev-parse', 'HEAD') -DiscardStderr).Output | Select-Object -First 1)" '30: and the trunk did not move'

    Write-Host "31. -AllCheckouts fast-forwards a stale trunk BEFORE the child runs, so the child sees the new settings" -ForegroundColor Cyan
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '31: exit 0'
    Assert-Has   $r "trunk fast-forwarded 1 commit(s) to origin before the run" '31: the fast-forward is said out loud'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID2 --scope project" '31: the child updated the id only the NEW settings enable'
    Assert-Before $r 'trunk fast-forwarded' 'CLAUDE-SHIM-CALLED plugin update' '31: the fast-forward came first'
    Assert-Has   $r '1 checkout(s) run, 0 skipped, 0 failed' '31: the checkout counts as run'

    Write-Host "32. -AllCheckouts skips a trunk that is behind AND diverged, with a hint naming sync-trunk" -ForegroundColor Cyan
    $div = New-StaleSetup -Name 'diverged'
    $dvCo = $div.Checkout
    [System.IO.File]::WriteAllText((Join-Path $dvCo 'local.txt'), 'local work', $Utf8)
    Invoke-Git (@('-C', $dvCo) + $gx + @('add', 'local.txt'))
    Invoke-Git (@('-C', $dvCo) + $gx + @('commit', '-q', '-m', 'local commit origin lacks'))
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $dvCo }); $ID2 = @(@{ scope = 'project'; projectPath = $dvCo }) }
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '32: exit 0 -- a skip is not a failure'
    Assert-Has   $r "skipped $dvCo -- its trunk is 1 commit(s) behind origin and cannot be fast-forwarded (diverged" '32: skipped, saying it is behind and why it cannot move'
    Assert-Has   $r 'run sync-trunk for it' '32: the hint names sync-trunk'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '32: and the child never ran'
    Assert-Has   $r '0 checkout(s) run, 1 skipped, 0 failed' '32: the summary counts the skip'

    Write-Host "33. -AllCheckouts only warns where origin cannot be reached, and still runs the child" -ForegroundColor Cyan
    Invoke-Git @('-C', $stCo, 'remote', 'set-url', 'origin', (Join-Path $sweep 'no-such-origin.git'))
    Set-InstallRecords -HomeDir $sweepHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $stCo }) }
    $r = Invoke-UPAll
    Assert-CleanExit -Run $r -Label '33: exit 0'
    Assert-Has   $r 'could not check whether the trunk is behind origin' '33: the warning is printed'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '33: and the child still ran'
    # --- 34-40. Step 2b: a bwj store's Asana scripts pin follows the update (#4941) -------------------
    #     A real clone of a bare origin (so origin/HEAD, the trunk check and ls-remote are real) and three
    #     doubles: move-scripts-pin, new-branch and ship-pr. Each double prints a marker line, which the
    #     script re-prints, so a scenario can tell which of them ran.
    $IDB = 'dkj-repo-workflow-bwj@ccs-fixture'
    $pinRoot = Join-Path $Fixture 'pin'
    $pinBare = Join-Path $pinRoot 'origin.git'
    $pinCo = Join-Path $pinRoot 'store'
    $pinDbl = Join-Path $pinRoot 'doubles'
    New-Item -ItemType Directory -Path $pinDbl -Force | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('init', '-q', '--bare', '-b', 'main', $pinBare) -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('clone', '-q', $pinBare, $pinCo) -DiscardStderr | Out-Null
    foreach ($kv in @(@('user.name', 't'), @('user.email', 't@example.invalid'), @('commit.gpgsign', 'false'))) {
        Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'config', $kv[0], $kv[1]) -DiscardStderr | Out-Null
    }
    Set-Enabled -RepoDir $pinCo -Ids @($ID1, $IDB)
    New-Item -ItemType Directory -Path (Join-Path $pinCo '.github\workflows') -Force | Out-Null
    [System.IO.File]::WriteAllText((Join-Path $pinCo '.github\workflows\asana-prio-label.yml'), "ref: old # v8.6.0`n", $Utf8)
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'add', '-A') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'commit', '-q', '-m', 'store') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'push', '-q', '-u', 'origin', 'main') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'remote', 'set-head', 'origin', '--auto') -DiscardStderr | Out-Null
    # A store of one of the two organisations, as configured; insteadOf sends every read to the bare origin.
    $pinUrl = 'https://github.com/BWJ-Development/pin-fixture.git'
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'remote', 'set-url', 'origin', $pinUrl) -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinCo, 'config', "url.$pinBare.insteadOf", $pinUrl) -DiscardStderr | Out-Null
    $pinHome = Join-Path $pinRoot 'home'
    $pinBin = Join-Path $pinRoot 'bin'
    New-Item -ItemType Directory -Path $pinHome, $pinBin -Force | Out-Null
    Set-InstallRecords -HomeDir $pinHome -Records @{ $ID1 = @(@{ scope = 'project'; projectPath = $pinCo }); $IDB = @(@{ scope = 'project'; projectPath = $pinCo }) }
    New-ClaudeShim -BinDir $pinBin
    $pinReceipt = Join-Path $pinRoot 'receipt.ps1'
    New-Receipt -Path $pinReceipt

    function Set-PinDouble {
        # 'move' would move and then moves the prio-label pin to $Version; 'current', 'left' and 'fail'
        # answer the way move-scripts-pin does for those states.
        param([string]$Mode, [string]$Version = '9.1.0')
        $wf = '.github/workflows/asana-prio-label.yml'
        $body = "param([string]`$RepoRoot = '', [switch]`$DryRun, [string]`$Version = '')`r`nWrite-Host `"PIN-DOUBLE dry=`$DryRun version=`$Version`"`r`n"
        $body += switch ($Mode) {
            'move'    { "if (`$DryRun) { Write-Host '  [WOULD] $wf -- pin moved, v8.6.0 -> v$Version (abc).'; exit 0 }`r`n[System.IO.File]::AppendAllText((Join-Path `$RepoRoot '$wf'), `"ref: new # v$Version``n`")`r`nWrite-Host '  [MOVED] $wf -- pin moved, v8.6.0 -> v$Version (abc).'`r`nexit 0`r`n" }
            'current' { "Write-Host '  [OK]    $wf -- already pinned to v$Version.'`r`nexit 0`r`n" }
            'left'    { "Write-Host '  [LEFT]  $wf -- differs from the template beyond its pin.'`r`nexit 2`r`n" }
            'fail'    { "Write-Host '[ERROR] move-scripts-pin: could not read the commit.'`r`nexit 1`r`n" }
        }
        [System.IO.File]::WriteAllText((Join-Path $pinDbl 'pin.ps1'), $body, $Utf8Ascii)
    }
    # new-branch: cut the branch and commit a scaffold shaped like the real one, as its park commit does.
    $nbBody = @'
param([string]$Name, [string]$Title, [string]$RepoRoot)
Write-Host "NEWBRANCH-DOUBLE $Name | $Title"
git -C $RepoRoot checkout -q -b $Name
$doc = '.dkj/dkj-repo-workflow/' + ($Name -replace '/', '-') + '.md'
New-Item -ItemType Directory -Path (Join-Path $RepoRoot '.dkj/dkj-repo-workflow') -Force | Out-Null
$t = "## $Name`n`n> guidance`n`n### PLAN`n`n### CREATE`n`n- [ ] TODO: the first step of this branch`n`n### TEST`n`n### DEPLOY: $Name`n`n**Score:**`n`n#### What makes this deploy extra special`n`n**Score:**`n`n#### Pull Request`n`n$Title`n"
[System.IO.File]::WriteAllText((Join-Path $RepoRoot $doc), $t)
git -C $RepoRoot add -- $doc
git -C $RepoRoot commit -q -m "park: $Name (the branch files only)"
exit 0
'@
    [System.IO.File]::WriteAllText((Join-Path $pinDbl 'new-branch.ps1'), $nbBody, $Utf8Ascii)
    function Set-ShipDouble {
        # Records its arguments and returns to the trunk, as ship-pr does once the PR exists.
        param([int]$Code = 0)
        $body = "Write-Host `"SHIP-DOUBLE `$args`"`r`ngit checkout -q main`r`nexit $Code`r`n"
        [System.IO.File]::WriteAllText((Join-Path $pinDbl 'ship.ps1'), $body, $Utf8Ascii)
    }
    function Invoke-UPPin {
        param([string[]]$Extra = @())
        $prevPath = $env:PATH
        $prevProj = $env:CLAUDE_PROJECT_DIR
        $env:PATH = "$pinBin;$prevPath"
        $env:CLAUDE_PROJECT_DIR = $pinCo
        try {
            $a = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $Script, '-RootOverride', $pinCo,
                   '-UserHomeOverride', $pinHome, '-ReceiptScriptOverride', $pinReceipt,
                   '-PinScriptOverride', (Join-Path $pinDbl 'pin.ps1'),
                   '-NewBranchScriptOverride', (Join-Path $pinDbl 'new-branch.ps1'),
                   '-ShipScriptOverride', (Join-Path $pinDbl 'ship.ps1')) + $Extra
            <#
                ONE RE-RUN, AND ONLY FOR A RUN WHOSE STEP 2B NEVER RAN BECAUSE OF #1931 (#5100). An
                unmeasured plugin-update capture counts as a failed update, so step 2b prints "skipped --
                a plugin update above failed" and returns before it reads or writes anything
                (update-plugins.ps1, the $updateFailures guard). Every assert in 34-47 is about what step
                2b did, so that run is red by construction -- and the scenarios chain (35-35d need the
                branch 34 cuts), so a substitute assert in the style of Assert-Summary would only move the
                red one scenario down. Measured on PR #5102: 35d and 38 red in one CI run, both printing
                the marker and the skip line. The re-run starts from the same fixture state because the
                skipped run changed none of it, and it is an independent draw of the 2.8% race -- not the
                capture re-read native-capture-lib declines to retry. A second unmeasured run is returned
                as it is, and its asserts fail.
            #>
            for ($attempt = 1; $attempt -le 2; $attempt++) {
                $run = Invoke-NativeCapture -FilePath 'powershell' -Arguments $a -Utf8
                $joined = ($run.Output | ForEach-Object { "$_" }) -join "`n"
                $unmeasuredSkip = ($joined -match 'no measurable exit code') -and ($joined -match 'skipped -- a plugin update above failed')
                if (-not $unmeasuredSkip -or $attempt -eq 2) { break }
                Write-Host "  [RE-RUN] a plugin-update capture had no measurable exit code (#1931), so step 2b never ran -- running the scenario once more (#5100)" -ForegroundColor Yellow
            }
            return [pscustomobject]@{ Code = $run.ExitCode; Text = $joined; Squish = ($joined -replace '\s', '') }
        } finally {
            $env:PATH = $prevPath
            if ($null -eq $prevProj) { Remove-Item Env:\CLAUDE_PROJECT_DIR -ErrorAction SilentlyContinue } else { $env:CLAUDE_PROJECT_DIR = $prevProj }
        }
    }
    function Get-PinGit { param([string[]]$GitArgs) return ((@((Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $pinCo) + $GitArgs) -DiscardStderr).Output) | ForEach-Object { "$_" }) -join "`n").Trim() }

    Write-Host "34. a pin behind on a clean trunk is moved on its own branch, the document filled, and shipped with -HandOff" -ForegroundColor Cyan
    Set-PinDouble -Mode 'move'
    Set-ShipDouble
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '34: exit 0'
    Assert-Has   $r 'NEWBRANCH-DOUBLE fix/asana-scripts-pin-9-1-0 | Asana workflows: shared scripts pin moved to v9.1.0' '34: new-branch cut the versioned branch with its title'
    Assert-Has   $r 'SHIP-DOUBLE -HandOff -NoResolves' '34: ship-pr ran with -HandOff -NoResolves'
    Assert-Before $r 'CLAUDE-SHIM-CALLED plugin update' 'PIN-DOUBLE' '34: the pin step runs after the plugin update'
    Assert-Equal 'main' (Get-PinGit @('branch', '--show-current')) '34: the checkout is back on the trunk'
    $pinDoc = Get-PinGit @('show', 'fix/asana-scripts-pin-9-1-0:.dkj/dkj-repo-workflow/fix-asana-scripts-pin-9-1-0.md')
    Assert-True ($pinDoc -match '- \[x\] move-scripts-pin moved the shared-scripts pin to v9\.1\.0 in `\.github/workflows/asana-prio-label\.yml`') '34: CREATE names the moved workflow'
    Assert-True ($pinDoc -notmatch '- \[ \]') '34: no step is left open'
    Assert-True ($pinDoc -match '\*\*Score:\*\* 1' -and $pinDoc -match 'N/A\s+\*\*Score:\*\* N/A') '34: the first tier is scored 1, the other N/A'
    Assert-True ((Get-PinGit @('show', 'fix/asana-scripts-pin-9-1-0:.github/workflows/asana-prio-label.yml')) -match 'v9\.1\.0') '34: the moved pin is committed on the branch'
    Assert-Summary -Run $r -Needle 'the Asana scripts pin moved and shipped' -Label '34: the summary says it shipped'

    function Set-GhDouble {
        # A gh.cmd on PATH answering 'gh pr list --json number,state' with $Json, exiting $Code (#5001).
        # A .cmd for the reason New-ClaudeShim gives: Invoke-NativeCapture resolves 'gh' as an executable.
        param([string]$Json = '[]', [int]$Code = 0)
        $body = "@echo off`r`necho GH-DOUBLE %* 1>&2`r`necho $Json`r`nexit /b $Code`r`n"
        [System.IO.File]::WriteAllText((Join-Path $pinBin 'gh.cmd'), $body, $Utf8Ascii)
    }

    Write-Host "35. a branch for that pin already there, with its PR open, is not cut twice" -ForegroundColor Cyan
    Set-GhDouble -Json '[{"number":77,"state":"OPEN"}]'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '35: exit 0'
    Assert-Has   $r "'fix/asana-scripts-pin-9-1-0' already exists, and its PR #77 is still open" '35: the existing branch and its open PR are named'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '35: no branch is cut'
    Assert-Lacks $r 'SHIP-DOUBLE' '35: nothing is shipped'

    Write-Host "35b. a branch for that pin with NO PR is a failure, not 'likely still open' (#5001)" -ForegroundColor Cyan
    Set-GhDouble -Json '[]'
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35b: exit 1 -- a parked move that never shipped counts against the run'
    Assert-Has   $r "'fix/asana-scripts-pin-9-1-0' already exists, but it has no PR at all" '35b: it says there is no PR'
    Assert-Has   $r 'git checkout fix/asana-scripts-pin-9-1-0, then ship-pr -HandOff -NoResolves' '35b: it names how to finish it'
    Assert-Lacks $r 'likely still open' '35b: the old guess is gone'
    Assert-Has   $r 'the Asana scripts pin move failed' '35b: the red summary counts it'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '35b: no branch is cut'

    Write-Host "35c. a branch whose only PR was closed unmerged is a failure naming that PR" -ForegroundColor Cyan
    Set-GhDouble -Json '[{"number":78,"state":"CLOSED"}]'
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35c: exit 1'
    Assert-Has   $r 'its PR #78 was closed unmerged' '35c: the closed PR is named'

    Write-Host "35d. a GitHub that cannot be asked only skips" -ForegroundColor Cyan
    Set-GhDouble -Json '' -Code 1
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '35d: exit 0 -- an unanswered question is not a failure'
    Assert-Has   $r 'GitHub could not be asked whether it has a PR' '35d: the skip says why'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '35d: no branch is cut'
    Set-GhDouble

    #     The branch another machine pushed (#5399): cut in a second clone, so its commit is not in the store's
    #     object database until the step fetches it. $AgeMinutes dates the tip.
    $pinOther = Join-Path $pinRoot 'other'
    Invoke-NativeCapture -FilePath 'git' -Arguments @('clone', '-q', $pinBare, $pinOther) -DiscardStderr | Out-Null
    function Push-OtherPinBranch {
        param([string]$Name, [int]$AgeMinutes)
        $prevDate = $env:GIT_COMMITTER_DATE
        $env:GIT_COMMITTER_DATE = "$([DateTimeOffset]::UtcNow.AddMinutes(-$AgeMinutes).ToUnixTimeSeconds()) +0000"
        try {
            foreach ($ga in @(@('checkout', '-q', '-B', $Name, 'origin/main'),
                    @('-c', 'user.name=o', '-c', 'user.email=o@example.invalid', '-c', 'commit.gpgsign=false', 'commit', '-q', '--allow-empty', '-m', "park: $Name"),
                    @('push', '-q', '-f', 'origin', $Name))) {
                Invoke-NativeCapture -FilePath 'git' -Arguments (@('-C', $pinOther) + $ga) -DiscardStderr | Out-Null
            }
        } finally {
            if ($null -eq $prevDate) { Remove-Item Env:\GIT_COMMITTER_DATE -ErrorAction SilentlyContinue } else { $env:GIT_COMMITTER_DATE = $prevDate }
        }
    }
    $pinFlight = 'fix/asana-scripts-pin-9-1-5'
    Set-PinDouble -Mode 'move' -Version '9.1.5'

    Write-Host "35e. a fresh branch on origin with no PR yet is another run shipping, not a failure (#5399)" -ForegroundColor Cyan
    Push-OtherPinBranch -Name $pinFlight -AgeMinutes 2
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '35e: exit 0 -- a pin in flight does not fail the run'
    # Not the exact minute: a loaded runner can take one between the commit and the read.
    Assert-Has   $r 'minute(s) ago and has no PR yet: another run is probably shipping this pin now' '35e: it says another run is probably shipping it'
    Assert-Lacks $r 'delete it on origin' '35e: the harmful advice is not given'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '35e: no branch is cut'

    Write-Host "35f. the same fresh branch whose PR was closed unmerged is still a failure" -ForegroundColor Cyan
    Set-GhDouble -Json '[{"number":80,"state":"CLOSED"}]'
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35f: exit 1'
    Assert-Has   $r 'its PR #80 was closed unmerged' '35f: the closed PR is named'
    Set-GhDouble

    Write-Host "35g. a fresh branch this checkout holds itself is its own parked run, so a failure" -ForegroundColor Cyan
    Get-PinGit @('branch', $pinFlight, 'main') | Out-Null
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35g: exit 1'
    Assert-Has   $r "'$pinFlight' already exists, but it has no PR at all" '35g: today''s line stands'
    Get-PinGit @('branch', '-D', $pinFlight) | Out-Null

    Write-Host "35h. an old branch on origin with no PR is still a failure (#5001)" -ForegroundColor Cyan
    Push-OtherPinBranch -Name $pinFlight -AgeMinutes 120
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35h: exit 1'
    Assert-Has   $r "'$pinFlight' already exists, but it has no PR at all" '35h: today''s line stands'

    Write-Host "35i. a tip dated hours in the future is not read as fresh" -ForegroundColor Cyan
    Push-OtherPinBranch -Name $pinFlight -AgeMinutes -120
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '35i: exit 1'
    Assert-Has   $r "'$pinFlight' already exists, but it has no PR at all" '35i: today''s line stands'

    Write-Host "36. a checkout off its trunk is told the command and left alone" -ForegroundColor Cyan
    Set-PinDouble -Mode 'move' -Version '9.2.0'
    Get-PinGit @('checkout', '-q', '-b', 'feat/mid-work') | Out-Null
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '36: exit 0 -- a skip is not a failure'
    Assert-Has   $r 'not moved -- the checkout is not on its trunk' '36: the skip says why'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '36: no branch is cut'
    Assert-Has   $r 'the Asana scripts pin not moved (see step 2b)' '36: the summary points at step 2b'
    Get-PinGit @('checkout', '-q', 'main') | Out-Null

    Write-Host "36b. a checkout left on a pin branch whose PR merged is sent back to the trunk, not to ship-pr (#5270)" -ForegroundColor Cyan
    Get-PinGit @('checkout', '-q', 'fix/asana-scripts-pin-9-1-0') | Out-Null
    Set-GhDouble -Json '[{"number":79,"state":"MERGED"}]'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '36b: exit 0 -- a stranded checkout is a skip, not a failure'
    Assert-Has   $r "still on 'fix/asana-scripts-pin-9-1-0', whose PR #79 already merged" '36b: the merged PR is named'
    Assert-Has   $r 'git checkout main, then prune-merged.ps1' '36b: the way back is named'
    Assert-Lacks $r 'then ship it through the PR' '36b: the ship route is not advised'
    Assert-Lacks $r 'PIN-DOUBLE' '36b: the probe does not judge the branch tree'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '36b: no branch is cut'
    Assert-Lacks $r 'SHIP-DOUBLE' '36b: nothing is shipped'
    Assert-Equal 'fix/asana-scripts-pin-9-1-0' (Get-PinGit @('branch', '--show-current')) '36b: the checkout is not switched for the owner'

    Write-Host "36c. a pin branch whose PR is still open keeps the ordinary off-trunk line" -ForegroundColor Cyan
    Set-GhDouble -Json '[{"number":80,"state":"OPEN"}]'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '36c: exit 0'
    Assert-Has   $r 'not moved -- the checkout is not on its trunk' '36c: the off-trunk line stands'
    Assert-Lacks $r 'already merged' '36c: no merged claim'
    Get-PinGit @('checkout', '-q', 'main') | Out-Null
    Set-GhDouble

    Write-Host "37. a workflow left for the maintainer is reported, and nothing is cut" -ForegroundColor Cyan
    Set-PinDouble -Mode 'left'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '37: exit 0'
    Assert-Has   $r '[LEFT]' '37: the [LEFT] line is shown'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '37: no branch is cut'
    Assert-Has   $r 'an Asana workflow left for the maintainer' '37: the summary says so'

    Write-Host "38. a move that started and did not ship is a failure, naming the parked branch" -ForegroundColor Cyan
    Set-PinDouble -Mode 'move' -Version '9.2.0'
    Set-ShipDouble -Code 1
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '38: exit 1'
    Assert-Has   $r 'ship-pr exited 1; the pin move is committed on fix/asana-scripts-pin-9-2-0' '38: the failure names the branch'
    Assert-Has   $r 'the Asana scripts pin move failed' '38: the red summary counts it'
    Get-PinGit @('checkout', '-q', 'main') | Out-Null
    Set-ShipDouble

    Write-Host "39. a pin move that cannot be judged only warns" -ForegroundColor Cyan
    Set-PinDouble -Mode 'fail'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '39: exit 0'
    Assert-Has   $r 'move-scripts-pin could not judge the pin' '39: the warning is printed'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '39: no branch is cut'

    Write-Host "41. a checkout whose origin is not a DKJ-Solutions or BWJ-Development repo is never shipped to" -ForegroundColor Cyan
    Set-PinDouble -Mode 'move' -Version '9.4.0'
    Get-PinGit @('remote', 'set-url', 'origin', 'https://github.com/someone-else/pin-fixture.git') | Out-Null
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '41: exit 0 -- a skip is not a failure'
    Assert-Has   $r 'origin is not a DKJ-Solutions or BWJ-Development repo' '41: the skip says why'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '41: no branch is cut'
    Get-PinGit @('remote', 'set-url', 'origin', $pinUrl) | Out-Null

    Write-Host "40. -SkipScriptsPin and -DryRun run no pin step" -ForegroundColor Cyan
    Set-PinDouble -Mode 'move' -Version '9.3.0'
    $r = Invoke-UPPin -Extra @('-SkipScriptsPin')
    Assert-CleanExit -Run $r -Label '40: -SkipScriptsPin exit 0'
    Assert-Has   $r 'skipped -- -SkipScriptsPin.' '40: -SkipScriptsPin is said'
    Assert-Lacks $r 'PIN-DOUBLE' '40: -SkipScriptsPin runs no pin script'
    $r = Invoke-UPPin -Extra @('-DryRun')
    Assert-CleanExit -Run $r -Label '40: -DryRun exit 0'
    Assert-Has   $r 'then step 2b: move-scripts-pin' '40: -DryRun names the step'
    Assert-Lacks $r 'PIN-DOUBLE' '40: -DryRun runs no pin script'

    # --- 42-47. #5095: a CLI sentence is not a move, and the pin target is the clone's release -------------
    Write-Host "42. the CLI says 'already at the latest version' but the resolved record is older than the clone" -ForegroundColor Cyan
    $c = New-Case 'stuck'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle 'plugin update'
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-ResolveFixture -HomeDir $c.Home -RepoDir $c.Repo -Plugins @{ 'dkj-specialists-alpha' = @('9.1.0', '9.0.0') }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '42: exit 1'
    Assert-Has $r "[STUCK] $ID1" '42: a [STUCK] line names the plugin'
    Assert-Has $r 'this checkout resolves v9.0.0, the marketplace clone holds v9.1.0' '42: both versions are named'
    Assert-Has $r 'spells its projectPath in other letter case' '42: the measured cause is named'
    # #5267: the uninstall runs from the RECORD's spelling, the settings file is restored, then the reinstall.
    $lowerRepo = $c.Repo.TrimEnd('\', '/').ToLowerInvariant()
    $iCd = $r.Text.IndexOf("Set-Location -LiteralPath '$lowerRepo'")
    $iUn = $r.Text.IndexOf("claude plugin uninstall $ID1 --scope project")
    $iBack = $r.Text.IndexOf("Set-Location -LiteralPath '$($c.Repo.TrimEnd('\', '/'))'")
    $iGit = $r.Text.IndexOf('git checkout -- .claude/settings.json')
    $iIn = $r.Text.IndexOf("claude plugin install $ID1 --scope project")
    Assert-True ($iCd -ge 0 -and $iUn -gt $iCd -and $iBack -gt $iUn -and $iGit -gt $iBack -and $iIn -gt $iGit) `
        '42: cd to the record''s spelling, uninstall, cd back, restore settings.json, install -- in that order (#5267)'
    Assert-Has $r '1 plugin record(s) still behind the clone after the update' '42: the red summary names it'
    Assert-Lacks $r 'already at the latest version, 0 failed' '42: it is not counted as already current'
    # #5291: a record that differs only in case is not handed to 'update --scope project', which would move
    # ANOTHER checkout's record under a success line.
    Assert-Lacks $r "CLAUDE-SHIM-CALLED plugin update $ID1" '42: the update is not run against a case-variant-only record (#5291)'
    Assert-Has   $r 'would move ANOTHER checkout''s record (#5291)' '42: the held call says why'
    Assert-Has   $r 'the update was not run, see above (#5291)' '42: the [STUCK] line says the update was held'

    Write-Host "42a. -DryRun prints a held call as a comment, not as a command to paste (#5291)" -ForegroundColor Cyan
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-Has   $r "# claude plugin update $ID1 --scope project -- not run" '42a: the held line is commented out'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '42a: -DryRun still runs nothing'

    Write-Host "42c. a checkout with both spellings recorded still runs the update (#5291)" -ForegroundColor Cyan
    $c = New-Case 'stuckboth'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle 'plugin update'
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-ResolveFixture -HomeDir $c.Home -RepoDir $c.Repo -Plugins @{ 'dkj-specialists-alpha' = @('9.1.0', '9.1.0') } -ExactCase
    $regPath = Join-Path $c.Home '.claude\plugins\installed_plugins.json'
    $reg = Get-Content -LiteralPath $regPath -Raw | ConvertFrom-Json
    $exact = @($reg.plugins."$ID1")[0]
    $lower = [pscustomobject]@{ scope = 'project'; projectPath = $c.Repo.ToLowerInvariant(); installPath = $exact.installPath; version = $exact.version }
    $reg.plugins."$ID1" = @($exact, $lower)
    [System.IO.File]::WriteAllText($regPath, ($reg | ConvertTo-Json -Depth 8), $Utf8)
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '42c: exit 0'
    Assert-Has   $r "CLAUDE-SHIM-CALLED plugin update $ID1 --scope project" '42c: an exact-case record keeps the update'
    Assert-Lacks $r '(#5291)' '42c: nothing is held'

    Write-Host "42d. both spellings recorded, the variant record behind: the update runs once more from the variant spelling (#5411)" -ForegroundColor Cyan
    $c = New-Case 'stuckvariant'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle 'plugin update' -RecordCwd
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-ResolveFixture -HomeDir $c.Home -RepoDir $c.Repo -Plugins @{ 'dkj-specialists-alpha' = @('9.1.0', '9.1.0') } -ExactCase
    $regPath = Join-Path $c.Home '.claude\plugins\installed_plugins.json'
    $reg = Get-Content -LiteralPath $regPath -Raw | ConvertFrom-Json
    $exact = @($reg.plugins."$ID1")[0]
    $lower = [pscustomobject]@{ scope = 'project'; projectPath = $c.Repo.ToLowerInvariant(); installPath = $exact.installPath; version = '9.0.0' }
    $reg.plugins."$ID1" = @($exact, $lower)
    [System.IO.File]::WriteAllText($regPath, ($reg | ConvertTo-Json -Depth 8), $Utf8)
    $lowerRepo = $c.Repo.TrimEnd('\', '/').ToLowerInvariant()
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '42d: exit 1'
    $nCalls = ([regex]::Matches($r.Text, [regex]::Escape("CLAUDE-SHIM-CALLED plugin update $ID1 --scope project"))).Count
    Assert-Equal 2 $nCalls '42d: the shim is called twice (checkout spelling, then variant spelling)'
    Assert-Has   $r "(from '$lowerRepo', a second spelling of this checkout's path, #5411)" '42d: the call line names the spelling it runs from'
    # Windows hands a process the on-disk spelling of its directory (the shim prints it in real case), so the
    # working directory is compared case-insensitively: the second call ran in the checkout, the first did not.
    $cwds = @([regex]::Matches($r.Text, 'CLAUDE-SHIM-CWD (.+)') | ForEach-Object { $_.Groups[1].Value.Trim() })
    Assert-True ($cwds.Count -ge 3 -and $cwds[1] -ine $lowerRepo -and $cwds[2] -ieq $lowerRepo) '42d: the second update call ran with the variant as working directory'
    Assert-Has   $r "[STUCK] $ID1" '42d: [STUCK] names the plugin'
    Assert-Has   $r "the record spelled '$lowerRepo' holds v9.0.0, the marketplace clone holds v9.1.0 (#5411)" '42d: the variant record is judged against the clone'
    Assert-Lacks $r '(#5291)' '42d: nothing is held'
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt -DryRun
    Assert-CleanExit -Run $r -Label '42d: -DryRun exit 0'
    $iCd = $r.Text.IndexOf("Set-Location -LiteralPath '$lowerRepo'")
    $iUp = $r.Text.IndexOf("claude plugin update $ID1 --scope project", [Math]::Max($iCd, 0))
    $iBack = $r.Text.IndexOf("Set-Location -LiteralPath '$($c.Repo.TrimEnd('\', '/'))'", [Math]::Max($iUp, 0))
    Assert-True ($iCd -ge 0 -and $iUp -gt $iCd -and $iBack -gt $iUp) '42d: -DryRun prints Set-Location to the variant, the update, then Set-Location back'
    Assert-Lacks $r 'CLAUDE-SHIM-CALLED' '42d: -DryRun runs nothing'

    Write-Host "42b. a stuck record under this checkout's own spelling keeps the plain uninstall + install pair" -ForegroundColor Cyan
    $c = New-Case 'stuckexact'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle 'plugin update'
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-ResolveFixture -HomeDir $c.Home -RepoDir $c.Repo -Plugins @{ 'dkj-specialists-alpha' = @('9.1.0', '9.0.0') } -ExactCase
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-Equal 1 $r.Code '42b: exit 1'
    Assert-Has   $r "[STUCK] $ID1" '42b: still [STUCK]'
    Assert-Has   $r "claude plugin uninstall $ID1 --scope project" '42b: the uninstall'
    Assert-Has   $r "claude plugin install $ID1 --scope project" '42b: ...and the reinstall'
    Assert-Lacks $r 'Set-Location -LiteralPath' '42b: no directory switch when no record differs in case'
    Assert-Lacks $r 'git checkout -- .claude/settings.json' '42b: no settings restore either'

    Write-Host "43. a genuinely current plugin is still counted as already current" -ForegroundColor Cyan
    $c = New-Case 'notstuck'
    New-ClaudeShim -BinDir $c.Bin -CurrentNeedle 'plugin update'
    New-Receipt -Path $c.Receipt
    Set-Enabled -RepoDir $c.Repo -Ids @($ID1)
    Set-ResolveFixture -HomeDir $c.Home -RepoDir $c.Repo -Plugins @{ 'dkj-specialists-alpha' = @('9.1.0', '9.1.0') }
    $r = Invoke-UP -Repo $c.Repo -UserHome $c.Home -BinDir $c.Bin -ReceiptPath $c.Receipt
    Assert-CleanExit -Run $r -Label '43: exit 0'
    Assert-Lacks $r '[STUCK]' '43: no [STUCK] line'
    Assert-Summary $r '1 already at the latest version' '43: counted as already current'
    Assert-Lacks $r "CLAUDE-SHIM-CALLED plugin update $ID1" '43: held, not run (#5291) -- the second look still counts it current'

    # Steps 44-47 reuse the pin store (a clean trunk on main, origin a BWJ-Development URL).
    $IDBW = 'dkj-repo-workflow-bwj'
    Write-Host "44. step 2b passes the clone's bwj version as -Version, to the probe and to the real move" -ForegroundColor Cyan
    Set-ResolveFixture -HomeDir $pinHome -RepoDir $pinCo -Plugins @{ 'dkj-specialists-alpha' = @('9.5.0', '9.5.0'); $IDBW = @('9.5.0', '9.5.0') }
    Set-PinDouble -Mode 'move' -Version '9.5.0'
    Set-ShipDouble
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '44: exit 0'
    Assert-Has   $r 'PIN-DOUBLE dry=True version=9.5.0' '44: the -DryRun probe got -Version 9.5.0'
    Assert-Has   $r 'PIN-DOUBLE dry=False version=9.5.0' '44: the real move got -Version 9.5.0'
    Assert-Has   $r 'NEWBRANCH-DOUBLE fix/asana-scripts-pin-9-5-0' '44: the branch carries the clone release'

    Write-Host "45. step 2b refuses a resolved bwj copy that differs from the clone" -ForegroundColor Cyan
    Set-ResolveFixture -HomeDir $pinHome -RepoDir $pinCo -Plugins @{ 'dkj-specialists-alpha' = @('9.5.0', '9.5.0'); $IDBW = @('9.5.0', '9.6.0') }
    Set-PinDouble -Mode 'move' -Version '9.6.0'
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '45: exit 0 -- a refusal is a warning'
    Assert-Has   $r 'step 2b does not run a stale copy of move-scripts-pin (#5095)' '45: the refusal names the reason'
    Assert-Has   $r 'resolves dkj-repo-workflow-bwj v9.6.0 but the marketplace clone holds v9.5.0' '45: both versions are named'
    Assert-Lacks $r 'PIN-DOUBLE' '45: no pin script ran'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '45: nothing was written'
    Assert-Summary $r 'the Asana scripts pin not judged (see step 2b)' '45: the summary says it was not judged'

    # --- 48-49. #5269: the pin is judged on a trunk brought up to origin ----------------------------------
    Set-ResolveFixture -HomeDir $pinHome -RepoDir $pinCo -Plugins @{ 'dkj-specialists-alpha' = @('9.5.0', '9.5.0'); $IDBW = @('9.5.0', '9.5.0') }
    # A double that WOULD move until the marker file (the move origin already carries) is in the tree.
    $originCarries = @'
param([string]$RepoRoot = '', [switch]$DryRun, [string]$Version = '')
Write-Host "PIN-DOUBLE dry=$DryRun version=$Version"
if (Test-Path -LiteralPath (Join-Path $RepoRoot 'pin-moved-on-origin.txt')) { Write-Host '  [OK]    already pinned.'; exit 0 }
Write-Host '  [WOULD] .github/workflows/asana-prio-label.yml -- pin moved, v8.6.0 -> v9.5.0 (abc).'
exit 0
'@
    [System.IO.File]::WriteAllText((Join-Path $pinDbl 'pin.ps1'), $originCarries, $Utf8Ascii)
    Set-ShipDouble
    $pinSide = Join-Path $pinRoot 'side'
    Invoke-NativeCapture -FilePath 'git' -Arguments @('clone', '-q', $pinBare, $pinSide) -DiscardStderr | Out-Null
    foreach ($kv in @(@('user.name', 't'), @('user.email', 't@example.invalid'), @('commit.gpgsign', 'false'))) {
        Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'config', $kv[0], $kv[1]) -DiscardStderr | Out-Null
    }
    [System.IO.File]::WriteAllText((Join-Path $pinSide 'pin-moved-on-origin.txt'), "moved`n", $Utf8)
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'add', '-A') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'commit', '-q', '-m', 'the pin move, merged on origin') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'push', '-q', 'origin', 'main') -DiscardStderr | Out-Null

    Write-Host "48. a trunk behind an origin that already carries the pin move is fast-forwarded first, and nothing is cut (#5269)" -ForegroundColor Cyan
    $r = Invoke-UPPin
    Assert-CleanExit -Run $r -Label '48: exit 0'
    Assert-Has   $r "trunk 'main' fast-forwarded by 1 commit(s) to origin before the pin is judged (#5269)" '48: the fast-forward is said out loud'
    Assert-Lacks $r '[WOULD]' '48: the stale tree never reported a move'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '48: no branch is cut'
    Assert-Lacks $r 'FAILED' '48: no failure'
    Assert-True (Test-Path -LiteralPath (Join-Path $pinCo 'pin-moved-on-origin.txt')) '48: the trunk now holds origin''s commit'

    Write-Host "49. an origin that cannot be fetched means the pin is not judged: warned, nothing written (#5269)" -ForegroundColor Cyan
    [System.IO.File]::WriteAllText((Join-Path $pinSide 'pin-moved-on-origin-2.txt'), "x`n", $Utf8)
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'add', '-A') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'commit', '-q', '-m', 'later') -DiscardStderr | Out-Null
    Invoke-NativeCapture -FilePath 'git' -Arguments @('-C', $pinSide, 'push', '-q', 'origin', 'main') -DiscardStderr | Out-Null
    $pinGone = "$pinBare-gone"
    Move-Item -LiteralPath $pinBare -Destination $pinGone
    try { $r = Invoke-UPPin } finally { Move-Item -LiteralPath $pinGone -Destination $pinBare }
    Assert-CleanExit -Run $r -Label '49: exit 0 -- a warning is not a failure'
    Assert-Has   $r 'the pin is not judged -- origin could not be fetched' '49: the warning says why'
    Assert-Lacks $r 'PIN-DOUBLE' '49: no pin script ran'
    Assert-Lacks $r 'NEWBRANCH-DOUBLE' '49: nothing was written'
    Assert-Summary $r 'the Asana scripts pin not judged (see step 2b)' '49: the summary says it was not judged'

    Write-Host "46. a bwj record flagged [STUCK] skips step 2b" -ForegroundColor Cyan
    Set-ResolveFixture -HomeDir $pinHome -RepoDir $pinCo -Plugins @{ 'dkj-specialists-alpha' = @('9.5.0', '9.5.0'); $IDBW = @('9.5.0', '9.4.0') }
    $r = Invoke-UPPin
    Assert-Equal 1 $r.Code '46: exit 1'
    Assert-Has   $r "[STUCK] $IDB" '46: bwj is flagged [STUCK]'
    Assert-Has   $r 'the installed dkj-repo-workflow-bwj is stuck behind the clone' '46: step 2b says it skipped, once'
    Assert-Lacks $r 'PIN-DOUBLE' '46: no pin script ran'
}
finally {
    if (Test-Path -LiteralPath $Fixture) { Remove-Item -Recurse -Force -LiteralPath $Fixture -ErrorAction SilentlyContinue }
}

# --- the tolerance itself, DRIVEN (issue #2114) ---------------------------------------------------
# THE STATE IT EXISTS FOR CANNOT BE WAITED FOR -- it is a race at a few percent per capture, so a
# scenario that waited for it would be the flakiest thing in the tree. The three inputs are fabricated
# instead, and the counters are asserted rather than the console.
Write-Host ''
Write-Host 'Assert-CleanExit: the three inputs' -ForegroundColor Cyan

$unmeasuredBefore = $script:unmeasured
$passBefore = $script:pass
$failBefore = $script:fail

$label = 'no measurable exit code -- the child ran, and what came back was not a measurement of how it ended (issue #1931); this normally settles on a re-run'
Assert-CleanExit -Run ([pscustomobject]@{ Code = 1; Text = "  FAILED ($label)" }) -Label 'driven: tolerated'
$afterUnmeasured = $script:unmeasured
$afterPass = $script:pass
$afterFail = $script:fail

Assert-Equal ($unmeasuredBefore + 1) $afterUnmeasured 'driven: an exit 1 carrying the unmeasured marker is COUNTED as tolerated'
Assert-Equal $passBefore $afterPass 'driven: ...and is not recorded as a pass -- the scenario proved less than a green line would claim'
Assert-Equal $failBefore $afterFail 'driven: ...nor as a failure -- the script did what it is specified to do'

# A REAL FAILURE STILL FAILS. Without this the helper would be a blanket "0 or 1" and every scenario
# above would stop testing the thing it was written for.
$failBeforeReal = $script:fail
Assert-CleanExit -Run ([pscustomobject]@{ Code = 1; Text = '  FAILED (exit 3)' }) -Label 'driven: a real exit 1 -- THIS RED LINE IS THE ASSERT WORKING, and it is given back below'
Assert-Equal ($failBeforeReal + 1) $script:fail 'driven: an exit 1 WITHOUT the marker is still a failure, so this is no blanket tolerance'
# ...and that deliberate failure is given back, so this suite's own verdict stays honest.
$script:fail = $failBeforeReal
$script:unmeasured = $unmeasuredBefore

Assert-CleanExit -Run ([pscustomobject]@{ Code = 0; Text = 'all good' }) -Label 'driven: a clean exit 0 is asserted exactly as before'

# --- the summary substitution, DRIVEN (issue #2288) ----------------------------------------------
# Same reasoning as the block above: the state is a race, so the three inputs are fabricated and the
# counters are asserted rather than the console.
Write-Host ''
Write-Host 'Assert-Summary: the three inputs' -ForegroundColor Cyan

$unmeasuredMarker = '  FAILED (no measurable exit code -- the child ran, and what came back was not a measurement of how it ended (issue #1931); this normally settles on a re-run)'
$redSummary = 'update-plugins: 1 marketplace refresh(es) failed, 0 plugin update(s) failed -- see FAILED lines above.'

# 1. Measured run: the green summary is asserted exactly as before.
$greenRun = New-DrivenRun "update-plugins: 1 marketplace(s) refreshed, 2 plugin(s) updated, 0 failed."
$passBeforeGreen = $script:pass
Assert-Summary -Run $greenRun -Needle '1 marketplace(s) refreshed' -Label 'driven: a measured run still asserts the GREEN summary'
Assert-Equal ($passBeforeGreen + 1) $script:pass 'driven: ...and it passed as an ordinary assert, with nothing substituted'

# 2. Unmeasured run that printed the red summary: the substitute passes, and nothing is tolerated.
$redRun = New-DrivenRun "$unmeasuredMarker`n$redSummary"
$passBeforeRed = $script:pass
$unmeasuredBeforeRed = $script:unmeasured
Assert-Summary -Run $redRun -Needle '1 marketplace(s) refreshed' -Label 'driven: an unmeasured run asserts the RED summary instead'
Assert-Equal ($passBeforeRed + 1) $script:pass 'driven: ...and that substitute is a real assert -- it is recorded as a pass'
Assert-Equal $unmeasuredBeforeRed $script:unmeasured 'driven: ...while the scenario counter is left alone, so one run is not counted twice'

# 3. THE SUBSTITUTE IS NOT A BLANKET PASS. An unmeasured run that printed NEITHER summary still fails
#    -- without this the helper would wave through a script that said nothing at all about its work.
$silentRun = New-DrivenRun "$unmeasuredMarker"
$failBeforeSilent = $script:fail
Assert-Summary -Run $silentRun -Needle '1 marketplace(s) refreshed' -Label 'driven: an unmeasured run with NO summary -- THIS RED LINE IS THE ASSERT WORKING, and it is given back below'
Assert-Equal ($failBeforeSilent + 1) $script:fail 'driven: ...so a run that printed neither summary is still a failure'
# ...and that deliberate failure is given back, exactly as the block above gives its own back.
$script:fail = $failBeforeSilent

Write-Host ''
Write-Host "Result: $script:pass pass, $script:fail fail." -ForegroundColor $(if ($script:fail -eq 0) { 'Green' } else { 'Red' })
# COUNTED AND PRINTED, NEVER FOLDED INTO EITHER FIGURE ABOVE. A tolerated exit is not a passed assert,
# and a run that quietly tolerated several is one where this suite proved less than its pass count
# suggests. It does not fail the run -- the script did what it is specified to do -- but a reader who
# sees this line knows which scenarios were waved through and why.
if ($script:unmeasured -gt 0) {
    Write-Host "         $script:unmeasured scenario(s) exited 1 on an UNMEASURED capture (#1931) and were tolerated rather than asserted -- see Assert-CleanExit." -ForegroundColor Yellow
}
if ($script:fail -gt 0) { exit 1 }
exit 0
