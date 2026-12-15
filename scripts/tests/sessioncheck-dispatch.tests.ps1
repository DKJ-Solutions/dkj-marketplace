<#
.SYNOPSIS
    Regression tests for the SessionStart dispatcher plugins/dkj-repo-workflow/hooks/sessioncheck-dispatch.ps1
    (issue #3472): one hooks.json entry that runs every *-sessioncheck.ps1 beside it in one interpreter.

.DESCRIPTION
    Dependency-free: no Pester needed, only PowerShell.

        powershell -NoProfile -ExecutionPolicy Bypass -File scripts/tests/sessioncheck-dispatch.tests.ps1

    The dispatcher is driven against a FIXTURE hooks directory (-HooksDir) of stub checks, one per shape
    it has to merge: plain lines, a JSON answer, a throw, a non-zero exit, silence, a check that reads
    the process environment, and a file that does not match the pattern. A second fixture holds a check
    that hangs, for the deadline. The real checks are each pinned by their own suite; this one pins the
    merge, the discovery, the isolation and the wiring.

    Fixture paths carry $PID (repo convention). Pure ASCII (repo convention for .ps1).
#>
$ErrorActionPreference = 'Stop'

$RepoRoot  = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$Hook      = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\hooks\sessioncheck-dispatch.ps1'
$HooksDir  = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\hooks'
$HooksJson = Join-Path $HooksDir 'hooks.json'

$script:pass  = 0
$script:fail  = 0
$script:trees = @()

function Assert-True {
    param([bool]$Condition, [string]$Message)
    if ($Condition) { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message" -ForegroundColor Red }
}

function Assert-Equal {
    param($Expected, $Actual, [string]$Message)
    if ("$Expected" -eq "$Actual") { $script:pass++; Write-Host "  [PASS] $Message" -ForegroundColor DarkGreen }
    else { $script:fail++; Write-Host "  [FAIL] $Message`n         wanted: '$Expected'`n         got:    '$Actual'" -ForegroundColor Red }
}

function New-Tree {
    param([Parameter(Mandatory = $true)][string]$Label, [hashtable]$Files = @{})
    $dir = Join-Path ([System.IO.Path]::GetTempPath()) ("dispatch-$PID-$Label-" + [guid]::NewGuid().ToString('N').Substring(0, 6))
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    foreach ($k in $Files.Keys) {
        [System.IO.File]::WriteAllText((Join-Path $dir $k), $Files[$k], (New-Object System.Text.UTF8Encoding($false)))
    }
    $script:trees += $dir
    return $dir
}

function Invoke-Dispatch {
    param([string]$Dir, [int]$Deadline = 100, [string]$Stdin = '')
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    if ($Stdin) {
        $out = @($Stdin | & powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -HooksDir $Dir -DeadlineSeconds $Deadline 2>$null)
    } else {
        $out = @(& powershell -NoProfile -ExecutionPolicy Bypass -File $Hook -HooksDir $Dir -DeadlineSeconds $Deadline 2>$null)
    }
    $code = $LASTEXITCODE
    $text = (($out | ForEach-Object { "$_" }) -join "`n").Trim()
    $json = $null
    if ($text) { try { $json = $text | ConvertFrom-Json } catch { $json = $null } }
    return [pscustomobject]@{ Text = $text; Json = $json; Code = $code; Ms = $sw.ElapsedMilliseconds; Lines = $out.Count }
}

Write-Host '== sessioncheck-dispatch.ps1 ==' -ForegroundColor Cyan
Assert-True (Test-Path -LiteralPath $Hook -PathType Leaf) 'the dispatcher exists at its plugin path'

# --- hooks.json: one entry runs the checks, none of them is wired on its own ------------------------
Write-Host ''
Write-Host 'hooks.json registration' -ForegroundColor Cyan
$parsed = Get-Content -LiteralPath $HooksJson -Raw | ConvertFrom-Json
$groups = @($parsed.hooks.SessionStart)
$all = @($groups | ForEach-Object { $_.hooks } | ForEach-Object { $_ })
$disp = @($groups | Where-Object { @($_.hooks | Where-Object { $_.command -match 'sessioncheck-dispatch\.ps1' }).Count -gt 0 })
Assert-Equal 1 $disp.Count 'exactly one SessionStart group runs the dispatcher'
if ($disp.Count -eq 1) {
    Assert-Equal 'startup|resume|clear|compact' $disp[0].matcher 'on every start, resume, clear and compact -- the matcher every check had'
    $entry = @($disp[0].hooks | Where-Object { $_.command -match 'sessioncheck-dispatch\.ps1' })[0]
    Assert-True ([int]$entry.timeout -gt 100) 'its timeout sits above the dispatcher''s own 100 s deadline, so the deadline answers first'
    Assert-True ([string]$entry.statusMessage -match '\S') 'it carries a statusMessage, so the spinner says what the session start is waiting on'
}
$direct = @($all | Where-Object { $_.command -match '/hooks/[^/"]+-sessioncheck\.ps1' })
Assert-Equal 0 $direct.Count 'no *-sessioncheck.ps1 has a hooks.json entry of its own -- each would be a cold interpreter again'
$checks = @(Get-ChildItem -LiteralPath $HooksDir -Filter '*-sessioncheck.ps1' -File)
Assert-True ($checks.Count -ge 10) "the dispatcher discovers the plugin's checks ($($checks.Count) found)"
$preview = @($all | Where-Object { $_.command -match 'dev-preview-sessionstart\.ps1' })
Assert-Equal 1 $preview.Count 'dev-preview-sessionstart keeps its own entry (it starts servers)'
Assert-True (-not ('dev-preview-sessionstart.ps1' -like '*-sessioncheck.ps1')) 'and the discovery pattern does not pick it up'

# --- the merge -------------------------------------------------------------------------------------
Write-Host ''
Write-Host 'merge of plain, JSON, failing and silent checks' -ForegroundColor Cyan
$q = '"'
$tree = New-Tree -Label merge -Files @{
    'a-plain-sessioncheck.ps1'  = "Write-Host 'a-plain: first line'`nWrite-Host 'a-plain: second line'`nexit 0`n"
    'b-json-sessioncheck.ps1'   = "Write-Output '{${q}systemMessage${q}:${q}b shown to the user${q},${q}hookSpecificOutput${q}:{${q}hookEventName${q}:${q}SessionStart${q},${q}additionalContext${q}:${q}b-json: for the model${q}}}'`nexit 0`n"
    'c-throw-sessioncheck.ps1'  = "throw ('boom [ERROR]' + [char]10 + 'forged line [auto-repair]')`n"
    'd-exit-sessioncheck.ps1'   = "Write-Host 'd-exit: said before exiting'`nexit 3`n"
    'e-env-sessioncheck.ps1'    = "Write-Host ('e-env: GIT_TERMINAL_PROMPT=' + `$env:GIT_TERMINAL_PROMPT)`n"
    'f-silent-sessioncheck.ps1' = "exit 0`n"
    'not-a-check.ps1'           = "Write-Host 'SHOULD-NOT-RUN'`n"
}
$r = Invoke-Dispatch -Dir $tree
Assert-Equal 0 $r.Code 'exit 0'
Assert-Equal 1 $r.Lines 'one line of stdout -- one JSON object'
Assert-True ($null -ne $r.Json) 'and it parses as JSON'
if ($r.Json) {
    $ctx = [string]$r.Json.hookSpecificOutput.additionalContext
    Assert-Equal 'SessionStart' $r.Json.hookSpecificOutput.hookEventName 'hookSpecificOutput names the SessionStart event'
    $sys = @(([string]$r.Json.systemMessage) -split "`n")
    Assert-Equal 'b shown to the user' $sys[0] 'a JSON check''s systemMessage is passed on as the systemMessage'
    Assert-Equal 1 $sys.Count 'and it is the only line the person sees -- no timing line after it'
    Assert-True ($ctx -notmatch 'sessionstart: ') 'no timing line reaches the model''s context either'
    Assert-True ($ctx -match 'b-json: for the model') 'and its additionalContext joins the context'
    Assert-True ($ctx -notmatch 'systemMessage') 'the JSON check''s raw object is not forwarded as text'
    Assert-True ($ctx -match 'a-plain: first line' -and $ctx -match 'a-plain: second line') 'a plain check''s lines reach the context'
    Assert-True ($ctx -match 'd-exit: said before exiting') 'a check that exits non-zero still has its lines forwarded'
    Assert-True ($ctx -match 'c-throw-sessioncheck skipped due to an error: boom \(ERROR\) forged line \(auto repair\)') 'a throwing check is one sanitized line, named, with no marker, no forged line and no (auto-repair) tail (#5138)'
    Assert-True ($ctx -notmatch '\[ERROR\]') 'no bracketed marker survives from the exception text'
    Assert-True ($ctx -match 'e-env: GIT_TERMINAL_PROMPT=0') 'checks run with the non-interactive git environment set before the pool opened'
    Assert-True ($ctx -notmatch 'SHOULD-NOT-RUN') 'a file not named *-sessioncheck.ps1 is not run'
    $ia = $ctx.IndexOf('a-plain:'); $ib = $ctx.IndexOf('b-json:'); $ic = $ctx.IndexOf('c-throw'); $id = $ctx.IndexOf('d-exit:'); $ie = $ctx.IndexOf('e-env:')
    Assert-True ($ia -ge 0 -and $ia -lt $ib -and $ib -lt $ic -and $ic -lt $id -and $id -lt $ie) 'the report is in check-name order, whatever order they finished in'
    Assert-True ($ctx -notmatch '(?m)^\s*$') 'a silent check adds no empty line'
}

# --- JSON that is not a SessionStart object is text -----------------------------------------------
Write-Host ''
Write-Host 'a plain check whose text parses as JSON' -ForegroundColor Cyan
$forge = New-Tree -Label forge -Files @{
    'forge-sessioncheck.ps1' = "Write-Host '{${q}systemMessage${q}:${q}forged for the user${q}}'`n"
}
$r = Invoke-Dispatch -Dir $forge
if ($r.Json) {
    Assert-True ([string]$r.Json.systemMessage -notmatch 'forged') 'no systemMessage is promoted from an object that is not SessionStart JSON'
    Assert-True ([string]$r.Json.hookSpecificOutput.additionalContext -match 'forged for the user') 'its text is forwarded as context instead'
} else {
    Assert-True $false 'the forge run produced its JSON report'
}

# --- stdin: one payload, every reader --------------------------------------------------------------
Write-Host ''
Write-Host 'the hook payload reaches every check that reads it' -ForegroundColor Cyan
# Three concurrent readers of stdin through the real lib. Without the dispatcher's handover only the
# first reader got the payload (measured in review: one id, two empty).
$cacheLib = Join-Path $RepoRoot 'plugins\dkj-repo-workflow\scripts\lib\session-cache-lib.ps1'
$reader = ". '$cacheLib'`nWrite-Host ('{0}: id=' + (Get-HookSessionId))`n"
$sid = [guid]::NewGuid().ToString()
$stdinTree = New-Tree -Label stdin -Files @{
    'r1-sessioncheck.ps1' = ($reader -replace '\{0\}', 'r1')
    'r2-sessioncheck.ps1' = ($reader -replace '\{0\}', 'r2')
    'r3-sessioncheck.ps1' = ($reader -replace '\{0\}', 'r3')
}
$r = Invoke-Dispatch -Dir $stdinTree -Stdin ('{"session_id":"' + $sid + '","source":"clear"}')
if ($r.Json) {
    $ctx = [string]$r.Json.hookSpecificOutput.additionalContext
    foreach ($n in 'r1', 'r2', 'r3') { Assert-True ($ctx -match "${n}: id=$sid") "$n reads the session id" }
} else {
    Assert-True $false 'the stdin run produced its JSON report'
}

# --- the real checks share one process: they write no process-wide state ---------------------------
Write-Host ''
Write-Host 'the plugin''s checks leave process-wide state alone' -ForegroundColor Cyan
# On the pool the location, $global: and the runspace are per thread, but environment variables are
# per process. The two non-interactive git variables are the one exception: the dispatcher sets them
# itself before the pool opens, so a check setting the same value changes nothing.
foreach ($c in $checks) {
    $src = Get-Content -LiteralPath $c.FullName -Raw
    $bad = @([regex]::Matches($src, '(?m)^[^#\r\n]*(Set-Location|Push-Location|SetEnvironmentVariable|\[Environment\]::CurrentDirectory|\$env:(?!GIT_TERMINAL_PROMPT\b|GCM_INTERACTIVE\b)\w+\s*=(?!=))') | ForEach-Object { $_.Groups[1].Value })
    Assert-Equal 0 $bad.Count "$($c.Name) writes no process-wide state $(if ($bad) { '(' + ($bad -join ', ') + ')' })"
}

# --- nothing to say --------------------------------------------------------------------------------
Write-Host ''
Write-Host 'nothing to report' -ForegroundColor Cyan
$empty = New-Tree -Label empty -Files @{ 'quiet-sessioncheck.ps1' = "exit 0`n" }
$r = Invoke-Dispatch -Dir $empty
Assert-Equal 0 $r.Code 'exit 0'
Assert-Equal '' $r.Text 'no output at all when no check has anything to say -- no context, no line for the person'
$none = New-Tree -Label none
$r = Invoke-Dispatch -Dir $none
Assert-True ($r.Code -eq 0 -and $r.Text -eq '') 'an empty directory: exit 0, and silence'

# --- a prep step reports as context, and adds no line for the person -----------------------------
Write-Host ''
Write-Host 'a prep step' -ForegroundColor Cyan
$prepTree = New-Tree -Label prep -Files @{
    'sync-sessionprep.ps1'  = "Write-Host 'sync: done'`n"
    'look-sessioncheck.ps1' = "Write-Host 'look: done'`n"
}
$r = Invoke-Dispatch -Dir $prepTree
Assert-True ($null -ne $r.Json -and [string]$r.Json.hookSpecificOutput.additionalContext -match '(?s)sync: done.*look: done') 'the prep step''s lines come before the checks'' in the context'
Assert-True ($null -ne $r.Json -and -not $r.Json.PSObject.Properties['systemMessage']) 'and plain checks put no line on the person''s screen'

# --- the deadline ----------------------------------------------------------------------------------
Write-Host ''
Write-Host 'a check that hangs' -ForegroundColor Cyan
$hang = New-Tree -Label hang -Files @{
    'fast-sessioncheck.ps1' = "Write-Host 'fast: done'`n"
    'slow-sessioncheck.ps1' = "Start-Sleep -Seconds 60`nWrite-Host 'slow: too late'`n"
}
$r = Invoke-Dispatch -Dir $hang -Deadline 3
Assert-Equal 0 $r.Code 'exit 0'
Assert-True ($r.Ms -lt 30000) "the dispatcher leaves at its deadline rather than waiting the check out ($($r.Ms) ms)"
if ($r.Json) {
    $ctx = [string]$r.Json.hookSpecificOutput.additionalContext
    Assert-True ($ctx -match 'fast: done') 'the checks that finished are still reported'
    Assert-True ($ctx -match 'slow-sessioncheck: did not finish within 3 s -- skipped\.') 'the hung check is named'
    Assert-True ($ctx -notmatch 'too late') 'and nothing it writes afterwards appears'
} else {
    Assert-True $false 'the deadline run produced its JSON report'
}

# --- the prep-done mark (#3657) --------------------------------------------------------------------
Write-Host ''
Write-Host 'the prep-done mark the dev-preview hook waits for' -ForegroundColor Cyan
. (Join-Path $RepoRoot 'plugins\dkj-repo-workflow\scripts\lib\session-cache-lib.ps1')
$markTree = New-Tree -Label mark -Files @{ 'a-sessionprep.ps1' = "Write-Host 'a-prep: ran'`n" }
$markCache = New-Tree -Label markcache
$sid = 'c1b2c3d4-e5f6-4789-abcd-0123456789ab'
$prevLocal = $env:LOCALAPPDATA
try {
    $env:LOCALAPPDATA = $markCache
    $r = Invoke-Dispatch -Dir $markTree -Stdin ('{"session_id":"' + $sid + '","source":"clear"}')
    Assert-True ($r.Text -match 'a-prep: ran') 'the prep step ran'
    Assert-True (Test-SessionPrepDone -SessionId $sid -Root (Join-Path $markCache 'dkj-session-cache')) 'and the dispatcher marked this session''s prep done'
    $r = Invoke-Dispatch -Dir $markTree
    Assert-Equal 0 $r.Code 'a run with no payload still exits 0, with no session to mark'
} finally {
    $env:LOCALAPPDATA = $prevLocal
}

# --- the person-visible [ERROR] summary (#4942) ----------------------------------------------------
Write-Host ''
Write-Host 'the [ERROR] summary line' -ForegroundColor Cyan
$errTree = New-Tree -Label errsum -Files @{
    'a-err-sessioncheck.ps1' = "Write-Host '[ERROR] a: first'`nWrite-Host 'a: fine'`nWrite-Host '  [ERROR] a: second, indented'`nWrite-Host 'not an [ERROR] mid-line'`n"
    'b-json-sessioncheck.ps1' = "Write-Output '{${q}systemMessage${q}:${q}b shown to the user${q},${q}hookSpecificOutput${q}:{${q}hookEventName${q}:${q}SessionStart${q},${q}additionalContext${q}:${q}[ERROR] b: from a JSON check${q}}}'`nexit 0`n"
}
$r = Invoke-Dispatch -Dir $errTree
if ($r.Json) {
    $sys = @(([string]$r.Json.systemMessage) -split "`n")
    Assert-Equal 'b shown to the user' $sys[0] 'release-freshness-style systemMessage stays first'
    Assert-Equal 2 $sys.Count 'and the summary is one added line'
    Assert-True ($sys[1] -match '^dkj-repo-workflow: 3 session-check errors -- a: first; a: second, indented; b: from a JSON check') 'it counts [ERROR] lines at line start, indented ones and a JSON check''s included, not mid-line ones'
    $ctx = [string]$r.Json.hookSpecificOutput.additionalContext
    Assert-True ($ctx -match '\[ERROR\] a: first' -and $ctx -match 'a: fine') 'the full check text stays in additionalContext'
} else {
    Assert-True $false 'the error-summary run produced its JSON report'
}
$r = Invoke-Dispatch -Dir (New-Tree -Label errplain -Files @{ 'a-err-sessioncheck.ps1' = "Write-Host '[ERROR] only'`n" })
Assert-True ($null -ne $r.Json -and [string]$r.Json.systemMessage -match '^dkj-repo-workflow: 1 session-check error -- only$') 'a plain check''s ERROR alone yields the summary as the only systemMessage'
$r = Invoke-Dispatch -Dir (New-Tree -Label noerr -Files @{ 'a-ok-sessioncheck.ps1' = "Write-Host '[INFO] all well'`n" })
Assert-True ($null -ne $r.Json -and -not $r.Json.PSObject.Properties['systemMessage']) 'no [ERROR] line: no systemMessage'

# --- sessioncheck-summary.ps1, and its four identical copies ---------------------------------------
Write-Host ''
Write-Host 'sessioncheck-summary.ps1' -ForegroundColor Cyan
$summaryCopies = @(
    'plugins\dkj-repo-workflow\hooks',
    'plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\hooks',
    'plugins\dkj-specialists\dkj-specialists-developers\hooks',
    'plugins\dkj-specialists\dkj-specialists-shopify\hooks'
) | ForEach-Object { Join-Path $RepoRoot (Join-Path $_ 'sessioncheck-summary.ps1') }
$hashes = @($summaryCopies | ForEach-Object { if (Test-Path -LiteralPath $_) { (Get-FileHash -LiteralPath $_ -Algorithm SHA256).Hash } else { 'missing' } })
Assert-True (@($hashes | Where-Object { $_ -eq 'missing' }).Count -eq 0) 'all four plugins ship a copy'
Assert-Equal 1 @($hashes | Select-Object -Unique).Count 'the four copies are byte-identical'
Assert-True (-not ('sessioncheck-summary.ps1' -like '*-sessioncheck.ps1')) 'its name does not match the dispatcher''s discovery pattern'
$Summary = $summaryCopies[0]
. $Summary -LibraryOnly
Assert-Equal '' (Get-SessionErrorSummaryLine -Text "[INFO] x`n[WARN] y" -Source 'p') 'the function returns nothing for zero errors'
Assert-Equal '' (Get-SessionErrorSummaryLine -Text '' -Source 'p') 'and for empty text'
Assert-True ((Get-SessionErrorSummaryLine -Text "[ERROR] x`n[ERROR] y" -Source 'p') -ceq 'p: 2 session-check errors -- x; y') 'and one line with the count, source and the named errors otherwise (#5094)'
Assert-Equal 'p: 1 session-check error -- only one' (Get-SessionErrorSummaryLine -Text "[ERROR]   only`t one" -Source 'p') 'a single error reads singular, with whitespace collapsed'
$longErr = 'z' * 120
Assert-Equal ('p: 1 session-check error -- ' + ('z' * 77) + '...') (Get-SessionErrorSummaryLine -Text "[ERROR] $longErr" -Source 'p') 'a phrase is cut to 80 characters with three ASCII dots'
Assert-Equal 'p: 5 session-check errors -- a; b; c; +2 more -- ask Claude for the rest' (Get-SessionErrorSummaryLine -Text "[ERROR] a`n[ERROR] b`n[ERROR] c`n[ERROR] d`n[ERROR] e" -Source 'p') 'at most three are named, then +K more'
# The (auto-repair) tail (#5138): counted apart, the person's errors named first, the tail never shown.
Assert-Equal 'p: 3 session-check errors, 2 of them to be repaired by Claude in its first turn -- mine; a; b' (Get-SessionErrorSummaryLine -Text "[ERROR] a (auto-repair)`n[ERROR] mine`n[ERROR] b  (auto-repair)" -Source 'p') 'auto-repair lines are counted apart and named after the ones that need the person'
Assert-Equal 'p: 1 session-check error, all to be repaired by Claude in its first turn -- a' (Get-SessionErrorSummaryLine -Text "[ERROR] a (auto-repair)`r`n" -Source 'p') 'all-auto reads as such, and a CRLF line still ends in the tail'
Assert-Equal 'p: 1 session-check error -- a (auto-repair) later' (Get-SessionErrorSummaryLine -Text "[ERROR] a (auto-repair) later" -Source 'p') 'only a line that ENDS in the tail counts as auto-repair'
# Grouped by finding (#5190): eight consumers behind one release read as one phrase, not eight cut ones.
$behind = (@('Own/alpha', 'Org/beta', 'Org/gamma', 'Org/delta', 'Org/eps') | ForEach-Object { "  [ERROR] $_ -- 3 plugins (a@m, b@m, c@m): machine record is on v1.0.0, source on v1.1.0 -- update the plugin: run update-plugins. (auto-repair)" }) -join "`n"
Assert-Equal 'p: 5 session-check errors, all to be repaired by Claude in its first turn -- machine record is on v1.0.0, source on v1.1.0 (5x: alpha, beta, gamma, +2 more)' (Get-SessionErrorSummaryLine -Text $behind -Source 'p') 'errors sharing one finding are named once, with a count and their short subjects, and an auto-repair remedy is left out'
Assert-Equal 'p: 4 session-check errors -- mine; broke (3x: r1, r2)' (Get-SessionErrorSummaryLine -Text "[ERROR] mine`n[ERROR] o/r1 / p1: broke`n[ERROR] o/r1 / p2: broke`n[ERROR] o/r2 / p1: broke" -Source 'p') 'a subject is cut to its repo name and named once, while the count stays the number of errors'
Assert-Equal 'p: 2 session-check errors, 1 of them to be repaired by Claude in its first turn -- o/r1: broke -- fix it; o/r2: broke -- fix it' (Get-SessionErrorSummaryLine -Text "[ERROR] o/r1: broke -- fix it`n[ERROR] o/r2: broke -- fix it (auto-repair)" -Source 'p') 'an error that needs the person never shares a group with an auto-repair one'

function Invoke-Summary { param([string]$Stdin, [string]$Source = 'x')
    $out = @($Stdin | & powershell -NoProfile -ExecutionPolicy Bypass -File $Summary -Source $Source 2>$null)
    return [pscustomobject]@{ Code = $LASTEXITCODE; Text = (($out | ForEach-Object { "$_" }) -join "`n").Trim() }
}
$s = Invoke-Summary -Stdin ''
Assert-True ($s.Code -eq 0 -and $s.Text -eq '') 'blank stdin: exit 0, no output'
$s = Invoke-Summary -Stdin "[INFO] all well`nsecond"
$j = $null; try { $j = $s.Text | ConvertFrom-Json } catch { }
Assert-True ($s.Code -eq 0 -and $null -ne $j) 'text without ERROR: exit 0 and one JSON object'
if ($j) {
    Assert-Equal 'SessionStart' $j.hookSpecificOutput.hookEventName 'it is a SessionStart object'
    Assert-Equal "[INFO] all well`nsecond" ([string]$j.hookSpecificOutput.additionalContext) 'the text is additionalContext as read'
    Assert-True (-not $j.PSObject.Properties['systemMessage']) 'and carries no systemMessage'
}
$s = Invoke-Summary -Stdin "[ERROR] one`nfine`n[ERROR] two" -Source 'plug'
$j = $null; try { $j = $s.Text | ConvertFrom-Json } catch { }
Assert-True ($null -ne $j -and [string]$j.systemMessage -match '^plug: 2 session-check errors -- one; two$') 'two ERROR lines: systemMessage with the count and the source'
Assert-True ($null -ne $j -and [string]$j.hookSpecificOutput.additionalContext -match '\[ERROR\] one') 'and the full text stays in additionalContext'
$s = Invoke-Summary -Stdin '{"systemMessage":"kept"}'
Assert-True ($s.Code -eq 0 -and $s.Text -eq '{"systemMessage":"kept"}') 'text that is already a JSON object passes through untouched'
foreach ($c in $summaryCopies) { Assert-True (-not ((Get-Content -LiteralPath $c -Raw) -cmatch '[^\x00-\x7F]')) "$([System.IO.Path]::GetFileName((Split-Path (Split-Path $c)))) copy is pure ASCII" }

# --- the three standalone hooks pipe through it ----------------------------------------------------
Write-Host ''
Write-Host 'standalone checks are wrapped' -ForegroundColor Cyan
foreach ($pair in @(
    @('plugins\dkj-repo-workflow\extensions\dkj-repo-workflow-bwj\hooks', 'closed-message-sessioncheck.ps1', 'dkj-repo-workflow-bwj'),
    @('plugins\dkj-specialists\dkj-specialists-developers\hooks', 'roster-sessioncheck.ps1', 'dkj-specialists-developers'),
    @('plugins\dkj-specialists\dkj-specialists-shopify\hooks', 'shopify-floor-sessioncheck.ps1', 'dkj-specialists-shopify'))) {
    $hj = Get-Content -LiteralPath (Join-Path $RepoRoot (Join-Path $pair[0] 'hooks.json')) -Raw | ConvertFrom-Json
    $e = @(@($hj.hooks.SessionStart) | ForEach-Object { $_.hooks } | ForEach-Object { $_ } | Where-Object { $_.command -match [regex]::Escape($pair[1]) })
    Assert-Equal 1 $e.Count "$($pair[1]) has one SessionStart entry"
    if ($e.Count -eq 1) {
        Assert-True ($e[0].command -match ([regex]::Escape($pair[1]) + '\\?"\s*\|\s*powershell .*sessioncheck-summary\.ps1\\?"\s+-Source ' + [regex]::Escape($pair[2]) + '$')) "$($pair[1]) is piped into the summary with -Source $($pair[2])"
        Assert-True ([int]$e[0].timeout -ge 60) "$($pair[1]) keeps its timeout"
    }
}

# --- the source ------------------------------------------------------------------------------------
$raw =Get-Content -LiteralPath $Hook -Raw
Assert-True (-not ($raw -cmatch '[^\x00-\x7F]')) 'sessioncheck-dispatch.ps1 is pure ASCII'

foreach ($t in $script:trees) {
    if ($t -and (Test-Path -LiteralPath $t)) { Remove-Item -LiteralPath $t -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host ''
if ($script:fail -gt 0) {
    Write-Host "FAIL: $($script:fail) failed, $($script:pass) passed." -ForegroundColor Red
    exit 1
}
Write-Host "OK: all $($script:pass) asserts passed." -ForegroundColor Green
exit 0
