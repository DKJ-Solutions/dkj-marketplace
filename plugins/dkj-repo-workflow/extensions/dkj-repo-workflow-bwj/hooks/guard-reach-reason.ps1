<#
.SYNOPSIS
    PreToolUse hook on the shell tools: refuses a 'gh issue create' or 'gh issue edit' that puts the reach
    label on an issue of an admitted repo whose body has no written 'Why <reach label>' section (#4057).

.DESCRIPTION
    THE RULE IS report-issue's STEP 1 (inbound #4057, the owner, November 13, 2026): the reach label is
    given only with its reason written into the issue -- who notices the defect, and what they notice --
    so the call is made with thought and can be checked afterwards. Measured in smartwatchbanden: 35
    issues filed with 'minor' since November 1, and not one said why. The parsing and the section test
    are in scripts/lib/reach-reason-rules.ps1; this file reads the payload, finds the body, and answers.

    WHICH CALLS. A create whose --label/-l names the reach label, and an edit whose --add-label does, on a
    repo report-issue admits (asana-mirror-gate.ps1's list, matched on the repo NAME). The body judged is
    the one the call will leave on the issue: its --body or --body-file where it passes one, else, for an
    edit, the issue's current body, read through gh. A create with no body at all is refused, since it
    carries no reason either.

    THE LABEL'S NAME is the TARGET repo's mirror label, not the session's (#4944): Get-RepoMirrorLabel gives
    the fixed label of a repo in its by-name table ('bwj' for dkj-marketplace, whichever repo the session
    runs in), else the session project's own (Get-ProjectMirrorLabel, #4665: Get-AsanaMirrorLabel, else
    Get-ReachLabel; the definition the other reach-label hooks use), defaulting to 'minor'. A call is judged
    under the label its own repo takes, so a store session filing '--label bwj' on dkj-marketplace is held
    to a '## Why bwj' section, and '--label bwj' on a store repo is not judged at all.

    IT FAILS OPEN, with a warning, the direction guard-asana-mirror chose for the same reason (#2482):
    a body it cannot read (gh absent, slow or logged out, a body file that is not there, a body on stdin,
    a body built at run time from a variable or a subexpression, a create's --template, --recover, --web
    or --editor) passes with a line on stderr naming what was not checked, and so does a repo it cannot
    name. A run-time body whose literal text already shows the section passes silently. A label
    added without its reason is cheap to repair; a guard that stops every issue edit while the tracker is
    unreachable is not.

    WHAT IT PRINTS is its own text, refs built from GitHub's owner/name character classes, and the label
    name from this repo's own config -- never a title or a body.

    Exit codes (PreToolUse contract): 2 = block and send stderr to Claude; 0 = allow.

    Pure ASCII (repo convention for .ps1). Tested by scripts/tests/guard-reach-reason.tests.ps1 in the
    source repo -- change one, run the other.
#>
$ErrorActionPreference = 'Stop'

# READ STDIN ONLY WHERE THERE IS A HANDLE, the guard every hook in this tree carries (#2264).
$raw = ''
if ([Console]::IsInputRedirected) { $raw = [Console]::In.ReadToEnd() }

# THE CHEAP PRE-GATE, the same test hooks.json makes in shell first.
if ($raw -notmatch 'gh(\.exe)?\s+issue\s+(create|edit)') { exit 0 }

foreach ($lib in @('asana-task-lib.ps1', 'asana-mirror-gate.ps1', 'reach-reason-rules.ps1')) {
    $libPath = Join-Path $PSScriptRoot "..\scripts\lib\$lib"
    if (-not (Test-Path -LiteralPath $libPath -PathType Leaf)) {
        [Console]::Error.WriteLine("guard-reach-reason: $lib not found beside this hook -- the reach-label reason check is OFF for this call. Reinstall or update the dkj-repo-workflow-bwj plugin.")
        exit 0
    }
    . $libPath
}

trap {
    [Console]::Error.WriteLine('guard-reach-reason: an unexpected error stopped the check -- it did NOT judge this call. Confirm by hand that an issue given the reach label says why in its body.')
    exit 0
}

# A BYTE-ORDER MARK IS NOT PART OF THE PAYLOAD (see guard-stale-paste-block.ps1).
$jsonText = [string]$raw
$brace = $jsonText.IndexOf('{')
if ($brace -gt 0) { $jsonText = $jsonText.Substring($brace) }
$command = ''
try { $command = [string](($jsonText | ConvertFrom-Json).tool_input.command) } catch { exit 0 }

$projectDir = if ($env:CLAUDE_PROJECT_DIR) { $env:CLAUDE_PROJECT_DIR } else { (Get-Location).Path }
$reach = Get-ProjectMirrorLabel -ProjectDir $projectDir
$label = $reach.Label
if ($reach.ReadFailed) {
    [Console]::Error.WriteLine("guard-reach-reason: scripts\repo-config.ps1 could not be read -- judging against the default reach label '$label'.")
}

# THE LABEL IS THE TARGET REPO'S, NOT THE SESSION'S (#4944). Calls are collected under the session's label
# and under every fixed label of the table, each as a (call, matched label) pair; below, a pair is kept only
# where its label is the one Get-RepoMirrorLabel gives the call's repo, so no call is judged twice.
$pairs = @()
foreach ($l in @(@($label) + @($script:AsanaMirrorFixedLabels.Values) | Select-Object -Unique)) {
    foreach ($inv in @(Get-ReachLabelInvocation -Command $command -ReachLabel $l)) {
        $pairs += [pscustomobject]@{ Call = $inv; Label = $l }
    }
}
if ($pairs.Count -eq 0) { exit 0 }

$deadline = [DateTime]::UtcNow.AddSeconds(25)
$currentRepo = $null
$refused = @()
$unchecked = @()
# Each finding keeps the label it was judged under (#4944); both helpers read $callLabel from the loop.
function Add-Refused { param([string]$What) $script:refused += [pscustomobject]@{ What = $What; Label = $callLabel } }
function Add-Unchecked { param([string]$What) $script:unchecked += [pscustomobject]@{ What = $What; Label = $callLabel } }
foreach ($pair in $pairs) {
    $c = $pair.Call
    $callLabel = $pair.Label
    $nwo = [string]$c.Repo
    # A --repo given as a variable is unknown, never the checkout's own repo (#4293): left empty, it reads
    # as 'repo unknown' below.
    if (-not $nwo -and -not $c.RepoUnknown) {
        if ($null -eq $currentRepo) {
            $currentRepo = ''
            $leftMs = [int]($deadline - [DateTime]::UtcNow).TotalMilliseconds
            if ($leftMs -gt 1000) {
                $run = Invoke-AsanaGhBounded -Arguments 'repo view --json nameWithOwner -q .nameWithOwner' -TimeoutMs ([Math]::Min(8000, $leftMs)) -WorkingDirectory $projectDir
                if ($run.Started -and -not $run.TimedOut -and $run.ExitCode -eq 0) { $currentRepo = ([string]$run.Out).Trim() }
            }
        }
        $nwo = $currentRepo
    }
    $what = if ($c.Kind -eq 'create') { 'the new issue' } else { (@($c.Numbers) | ForEach-Object { "#$_" }) -join ', ' }
    if ($nwo -notmatch '\A([A-Za-z0-9][A-Za-z0-9-]*)/([A-Za-z0-9._-]+)\z') { Add-Unchecked "$what (repo unknown)"; continue }
    $owner = $Matches[1]
    $name = $Matches[2]
    if ($script:AsanaMirrorAdmittedRepos -notcontains $name.ToLowerInvariant()) { continue }
    # Not this repo's label: judged under the other pair, or not at all (--label bwj on a store repo).
    if ($callLabel -ine (Get-RepoMirrorLabel -Repo $name -SessionLabel $label)) { continue }
    if ($c.Kind -eq 'create') { $what = "a new issue on $nwo" } else { $what = (@($c.Numbers) | ForEach-Object { "$nwo#$_" }) -join ', ' }

    switch ($c.BodySource) {
        'inline' {
            if (Test-ReachReasonSection -Body $c.Body -ReachLabel $callLabel) { break }
            if ($c.BodyDynamic) { Add-Unchecked "$what (body built at run time)" } else { Add-Refused $what }
        }
        'elsewhere' { Add-Unchecked "$what (body from a template, the browser or an editor)" }
        'file' {
            $path = if ([System.IO.Path]::IsPathRooted($c.BodyFile)) { $c.BodyFile } else { Join-Path $projectDir $c.BodyFile }
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Add-Unchecked "$what (body file not found)"; break }
            if (-not (Test-ReachReasonSection -Body ([System.IO.File]::ReadAllText($path)) -ReachLabel $callLabel)) { Add-Refused $what }
        }
        'stdin' { Add-Unchecked "$what (body on stdin)" }
        default {
            if ($c.Kind -eq 'create') { Add-Refused $what; break }
            foreach ($n in @($c.Numbers)) {
                $ref = "$nwo#$n"
                $leftMs = [int]($deadline - [DateTime]::UtcNow).TotalMilliseconds
                if ($leftMs -le 1000) { Add-Unchecked $ref; continue }
                $state = Read-AsanaIssueBlockState -Owner $owner -Repo $name -Number $n -TimeoutMs ([Math]::Min(20000, $leftMs)) -WorkingDirectory $projectDir
                if (-not $state.Ok) { Add-Unchecked $ref; continue }
                if (-not (Test-ReachReasonSection -Body ([string]$state.Body) -ReachLabel $callLabel)) { Add-Refused $ref }
            }
        }
    }
}

foreach ($group in @($unchecked | Group-Object Label)) {
    [Console]::Error.WriteLine("guard-reach-reason: could not read the body of $(@($group.Group | ForEach-Object { $_.What } | Select-Object -Unique) -join ', ') -- the reason check did NOT judge it. Confirm by hand that the body carries a '## Why $($group.Name)' section saying who notices the defect.")
}
if ($refused.Count -eq 0) { exit 0 }

foreach ($group in @($refused | Group-Object Label)) {
    $gl = $group.Name
    [Console]::Error.WriteLine("BLOCKED (guard-reach-reason): $(@($group.Group | ForEach-Object { $_.What }) -join ', ') would carry the reach label '$gl' with no '## Why $gl' section in its body.")
    [Console]::Error.WriteLine(@(
        "  The label puts an issue on the colleague-facing board and the management worklist, so it is given",
        '  only with its reason written into the issue (report-issue step 1, #4057). Add, in the body:',
        '',
        "    ## Why $gl",
        '    <who notices it -- management, the commissioner, or a customer they answer for -- and what they',
        '    notice; one or two sentences>',
        '',
        "  On an existing issue, write the section in the same move as the label (gh issue edit <n> --body",
        "  <body with the section> --add-label '$gl'). 'Visible on the storefront' alone does not answer it:",
        '  the test is whether that reader notices the DEFECT. If you cannot say who, leave the label off.',
        "  The label '$gl' also puts the issue on the Asana board, so once the section is written the card is",
        '  report-issue steps 2-3 -- whichever repo this session runs in.'
    ) -join "`n")
}
exit 2
